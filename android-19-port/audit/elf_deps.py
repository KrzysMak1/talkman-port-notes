#!/usr/bin/env python3
"""Compare native ELF linkage in two unpacked Android ROMs, without executing image code."""

import argparse
from collections import Counter, defaultdict, deque
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass, field
import os
from pathlib import Path, PurePosixPath
import posixpath
import re
import subprocess


WORK = Path(__file__).resolve().parents[2]
BASE = WORK / "rom-current-20261124"
Symbol = tuple[str, str]
SYMBOL_ROW = re.compile(
    r"^\s*\d+:\s+[0-9a-fA-F]+\s+\S+\s+\S+(?: specific>:\s+\d+)?"
    r"\s+(\S+)\s+(\S+)\s+(\S+)\s+(\S+)"
)
SHIM_TABLE = re.compile(
    rb"(?:/[a-zA-Z0-9_.+/@-]+\|[a-zA-Z0-9_.+-]+\.so:)*"
    rb"/[a-zA-Z0-9_.+/@-]+\|[a-zA-Z0-9_.+-]+\.so\x00"
)


@dataclass
class Elf:
    abi: tuple[str, str]
    needed: list[str] = field(default_factory=list)
    runpath: list[str] = field(default_factory=list)
    interpreter: str = ""
    imports: set[Symbol] = field(default_factory=set)
    exports: set[Symbol] = field(default_factory=set)


def read_elf(path):
    output = subprocess.run(
        ["readelf", "-h", "-lW", "-dW", "-Ws", str(path)],
        env={**os.environ, "LC_ALL": "C"}, capture_output=True, text=True, check=True,
    ).stdout
    elf = Elf(tuple(re.search(rf"^\s*{name}:\s*(.+)$", output, re.M)[1].strip()
                    for name in ("Class", "Machine")))
    dynamic_symbols = False
    for line in output.splitlines():
        if line.startswith("Symbol table "):
            dynamic_symbols = line.startswith("Symbol table '.dynsym'")
        if "(NEEDED)" in line:
            elf.needed.append(line.split("[", 1)[1].split("]", 1)[0])
        if "(RUNPATH)" in line:  # Android's linker ignores DT_RPATH.
            elf.runpath = line.split("[", 1)[1].split("]", 1)[0].split(":")
        if "Requesting program interpreter:" in line:
            elf.interpreter = line.split("interpreter: ", 1)[1].rstrip("]")
        if not dynamic_symbols or not (row := SYMBOL_ROW.match(line)):
            continue
        binding, visibility, section, name = row.groups()
        symbol, separator, version = name.partition("@")
        if section == "UND" and binding in {"GLOBAL", "UNIQUE"}:
            elf.imports.add((symbol, version.lstrip("@")))
        elif section != "UND" and binding in {"GLOBAL", "WEAK", "UNIQUE"}:
            if visibility in {"DEFAULT", "PROTECTED"}:
                elf.exports.add((symbol, version.lstrip("@")))
                if not separator or version.startswith("@"):
                    elf.exports.add((symbol, ""))
    return elf


def apex_manifest(path):
    """Read the string fields used by linkerconfig in apex_manifest.proto."""
    data = iter(path.read_bytes())

    def varint(first):
        result = first & 127
        shift = 7
        while first & 128:
            first = next(data)
            result |= (first & 127) << shift
            shift += 7
        return result

    strings = defaultdict(list)
    for first in data:
        number, wire = divmod(varint(first), 8)
        if wire == 0:
            varint(next(data))
            continue
        sizes = {1: 8, 5: 4}
        size = varint(next(data)) if wire == 2 else sizes[wire]
        value = bytes(next(data) for _ in range(size))
        if wire == 2 and number in {1, 7, 8}:
            strings[number].append(value.decode())
    return strings


class Image:
    def __init__(self, system, vendor, jobs):
        system, vendor = (path.absolute() for path in (system, vendor))
        if not system.is_dir() or not vendor.is_dir():
            raise ValueError(f"Brak katalogu obrazu: {system} lub {vendor}")
        self.mounts = {"/vendor": vendor}
        if (system / "system").is_dir():
            self.mounts.update({"/": system, "/system": system / "system"})
        else:
            self.mounts["/system"] = system
        for name in ("product", "system_ext"):
            directory = self.mounts["/system"] / name
            if directory.is_dir():
                self.mounts[f"/{name}"] = directory
        if (vendor / "odm").is_dir() and not (vendor / "odm").is_symlink():
            self.mounts["/odm"] = vendor / "odm"

        self.apexes = {}
        self.packaged = []
        for mount in ("/system", "/system_ext", "/product", "/vendor"):
            if mount not in self.mounts:
                continue
            for path in sorted((self.mounts[mount] / "apex").glob("*")):
                if path.suffix in {".apex", ".capex"} and path.is_file():
                    self.packaged.append(f"{mount}/apex/{path.name}")
                manifest = path / "apex_manifest.pb"
                if not path.is_symlink() and manifest.is_file():
                    fields = apex_manifest(manifest)
                    name = fields[1][0]
                    self.apexes[name] = fields
                    self.mounts[f"/apex/{name}"] = path

        props = {}
        for base in (self.mounts["/system"], vendor):
            path = base / "build.prop"
            if path.is_file():
                for line in path.read_text(errors="replace").splitlines():
                    if not line.startswith("#") and "=" in line:
                        key, value = line.split("=", 1)
                        props[key.strip()] = value.strip()
        self.treble = props.get("ro.treble.enabled") == "true"
        self.vndk = props.get("ro.vndk.version", "")
        self.llndk = {"libc.so", "libdl.so", "libm.so"}
        etc = self.mounts["/system"] / "etc"
        for path in (etc / f"llndk.libraries.{self.vndk}.txt", etc / "llndk.libraries.txt"):
            if path.is_file():
                self.llndk.update(path.read_text().split())

        self.mount_order = sorted(self.mounts, key=len, reverse=True)
        files = {}
        elf_paths = {}
        for mount in self.mount_order:
            base = self.mounts[mount]
            for directory, subdirs, names in os.walk(base):
                relative = Path(directory).relative_to(base)
                subdirs[:] = sorted(name for name in subdirs if
                                    base.joinpath(relative, name) not in self.mounts.values()
                                    and not (relative == Path(".") and name == "apex"
                                             and mount in {"/", "/system", "/system_ext",
                                                           "/product", "/vendor"}))
                for name in sorted(names):
                    path = Path(directory) / name
                    logical = posixpath.join(mount, (relative / name).as_posix())
                    if path.is_symlink() or not path.is_file() or path in files:
                        continue
                    files[path] = logical
                    with path.open("rb") as stream:
                        if stream.read(4) == b"\x7fELF":
                            elf_paths[logical] = path
        with ThreadPoolExecutor(max_workers=jobs) as pool:
            self.elfs = dict(zip(elf_paths, pool.map(read_elf, elf_paths.values())))
        self.paths = {path: name for name, path in elf_paths.items()}
        self.lookup_cache = {}
        self.deps_cache = {}
        self.shims = defaultdict(list)
        for name, path in elf_paths.items():
            if name not in {"/apex/com.android.runtime/bin/linker",
                            "/apex/com.android.runtime/bin/linker64"}:
                continue
            for table in SHIM_TABLE.findall(path.read_bytes()):
                for entry in table[:-1].decode().split(":"):
                    consumer, library = entry.split("|")
                    if resolved := self.resolve(consumer):
                        self.shims[self.elfs[name].abi, resolved].append(library)

    def resolve(self, name):
        """Resolve Android absolute/relative symlinks inside the virtual image."""
        if name not in self.lookup_cache:
            self.lookup_cache[name] = self._resolve(name)
        return self.lookup_cache[name]

    def _resolve(self, name):
        for _ in range(40):
            for mount in self.mount_order:
                if name == mount or name.startswith(mount.rstrip("/") + "/"):
                    break
            else:
                return None
            base = self.mounts[mount]
            current = base
            logical = mount
            parts = PurePosixPath(name[len(mount):].lstrip("/")).parts
            for index, part in enumerate(parts):
                current /= part
                if current.is_symlink():
                    target = os.readlink(current)
                    name = posixpath.normpath(posixpath.join(logical, target, *parts[index + 1:]))
                    break
                logical = posixpath.join(logical, part)
            else:
                return self.paths.get(current)
        return None

    def dependencies(self, name, namespace):
        key = name, namespace
        if key not in self.deps_cache:
            elf = self.elfs[name]
            dependencies = elf.needed + self.shims[(elf.abi, name)]
            self.deps_cache[key] = {dep: self.find(name, dep, namespace) for dep in dependencies}
        return self.deps_cache[key]

    def find(self, name, dep, namespace):
        elf = self.elfs[name]
        lib = "lib64" if elf.abi[0] == "ELF64" else "lib"
        origin = posixpath.dirname(name)
        paths = [path.replace("${ORIGIN}", origin).replace("$ORIGIN", origin)
                 .replace("${LIB}", lib) for path in elf.runpath]
        system = [f"/{part}/{lib}" for part in ("system", "system_ext", "product")]
        vendor = [f"/{part}/{lib}" for part in ("vendor", "odm")]
        apex = namespace.removeprefix("/apex/") if namespace.startswith("/apex/") else ""
        if "/" in dep:
            candidates = [dep] if dep.startswith("/") else []
        else:
            if namespace == "bootstrap":
                paths += [f"/system/{lib}/bootstrap", *system]
            elif apex:
                paths += [f"/apex/{apex}/{lib}"]
                if apex == "com.android.runtime":
                    paths += [f"/apex/{apex}/{lib}/bionic"]
                paths += system
            elif self.treble and namespace in {"vendor", "vndk"}:
                if namespace == "vendor":
                    paths += vendor
                if self.vndk:
                    paths += [f"/system/{lib}/vndk-{self.vndk}",
                              f"/system/{lib}/vndk-sp-{self.vndk}",
                              f"/apex/com.android.vndk.v{self.vndk}/{lib}"]
                if dep in self.llndk:
                    paths += system
            else:
                paths += system if self.treble else system + vendor
            candidates = [f"{path}/{dep}" for path in paths if path.startswith("/")]
            if namespace != "bootstrap":
                for provider, manifest in self.apexes.items():
                    if dep in manifest[7] and provider != apex:
                        candidates.append(f"/apex/{provider}/{lib}/{dep}")
        for candidate in candidates:
            found = self.resolve(posixpath.normpath(candidate))
            if found and self.elfs[found].abi == elf.abi:
                next_namespace = namespace
                if found.startswith("/apex/"):
                    next_namespace = "/".join(found.split("/")[:3])
                elif namespace in {"vendor", "vndk"} and dep in self.llndk:
                    next_namespace = "system"
                elif namespace in {"vendor", "vndk"} and "/vndk" in found:
                    next_namespace = "vndk"
                elif apex:
                    next_namespace = "system"
                return found, next_namespace
        return None

    def audit(self):
        findings = set()
        for name, elf in self.elfs.items():
            namespace = "system"
            if "/bootstrap/" in name or "/bootstrap/" in elf.interpreter:
                namespace = "bootstrap"
            elif name.startswith("/apex/"):
                namespace = "/".join(name.split("/")[:3])
            elif self.treble and name.startswith(("/vendor/", "/odm/")):
                namespace = "vendor"
            abi = f"{elf.abi[0][3:]} {elf.abi[1]}"
            if elf.interpreter:
                interp = self.resolve(elf.interpreter)
                if not interp or self.elfs[interp].abi != elf.abi:
                    findings.add(("interpreter", abi, name, elf.interpreter))
            for dep, provider in self.dependencies(name, namespace).items():
                if provider is None:
                    findings.add(("biblioteka", abi, name, dep))

            if not name.startswith(("/vendor/", "/odm/")) or not elf.imports:
                continue
            queue = deque([(name, namespace)])
            if elf.interpreter and interp and self.elfs[interp].abi == elf.abi:
                queue.append((interp, namespace))
            seen = set()
            remaining = elf.imports.copy()
            while queue and remaining:
                obj = queue.popleft()
                if obj in seen:
                    continue
                seen.add(obj)
                remaining.difference_update(self.elfs[obj[0]].exports)
                queue.extend(dep for dep in self.dependencies(*obj).values() if dep)
            for symbol, version in remaining:
                findings.add(("symbol", abi, name, f"{symbol}@{version}" if version else symbol))
        return findings


def report(new, old, output):
    new_findings, old_findings = new.audit(), old.audit()
    counts = Counter(kind for kind, *_ in new_findings)
    new_counts = Counter(kind for kind, *_ in new_findings - old_findings)
    lines = [
        "# Audyt ELF Talkman · 19.1 vs 18.1", "",
        f"Zbadano {len(new.elfs)} plików ELF w 19.1 i {len(old.elfs)} w 18.1 "
        f"(odpowiednio {len(new.apexes)} i {len(old.apexes)} katalogów APEX).",
        f"19.1 ma {counts['biblioteka']} nierozwiązanych wpisów DT_NEEDED i "
        f"{counts['symbol']} nierozwiązanych silnych importów vendor/ODM. "
        f"Nowe wpisy to {new_counts['biblioteka']} bibliotek i {new_counts['symbol']} symboli. "
        f"Brakujące interpretery ELF w 19.1: {counts['interpreter']}.", "",
        "Każdy wiersz oznacza parę plik–zależność dla ABI. NEW występuje tylko w 19.1, "
        "WSPÓLNE w obu obrazach, a 18.1 w starszym obrazie (także gdy plik usunięto "
        "lub przeniesiono). Symbole sprawdzono przez tablicę dynamiczną i domknięcie "
        "DT_NEEDED, z uwzględnieniem wersji ELF i tabeli shimów osadzonej w linkerze. "
        "Słabe importy pominięto.", "",
        "Oba obrazy Talkman używają wspólnej przestrzeni legacy, z bibliotekami "
        "systemowymi przed vendor. Model uwzględnia zainstalowane dowiązania Androida "
        "i eksportowane biblioteki APEX. Dla APEX stosuje uproszczony dostęp do "
        "systemu i eksportów innych modułów. Konfiguracja konkretnego procesu "
        "(w tym swcodec, SP-HAL, bootstrap, JNI, global group, dlopen i dlsym) "
        "może zmienić widoczność. Symbole wtyczek mogą pochodzić z procesu-gospodarza. "
        "Brak symbolu może być skutkiem brakującej biblioteki z tej samej listy. "
        "Zgodność nazw i wersji nie dowodzi zgodności ABI ani działania HAL.", "",
        "Zakres obejmuje pliki ELF na system/vendor i rozpakowane payloady APEX. "
        "APK, archiwa APEX/CAPEX, pliki w /data oraz ramdisk są poza tym przebiegiem.",
    ]
    if new.packaged or old.packaged:
        lines.append("APEX/CAPEX w archiwach: " + ", ".join(sorted(set(new.packaged + old.packaged))))
    lines += ["", "| Różnica | Rodzaj | ABI | Plik | Zależność |",
              "|---|---|---|---|---|"]
    for label, findings in (("NEW", new_findings - old_findings),
                            ("WSPÓLNE", new_findings & old_findings),
                            ("18.1", old_findings - new_findings)):
        for kind, abi, name, dep in sorted(findings):
            lines.append(f"| {label} | {kind} | {abi} | `{name}` | `{dep}` |")
    output.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"{output}: 19.1={len(new.elfs)} ELF, 18.1={len(old.elfs)} ELF, "
          f"NEW={len(new_findings - old_findings)}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--new", type=Path, nargs=2, metavar=("SYSTEM", "VENDOR"),
                        default=[BASE / "built12/system", BASE / "built12/vendor"])
    parser.add_argument("--old", type=Path, nargs=2, metavar=("SYSTEM", "VENDOR"),
                        default=[BASE / "built/system-sig", BASE / "built/vendor-sig"])
    parser.add_argument("--output", type=Path, default=Path(__file__).with_name("elf-report.md"))
    parser.add_argument("--jobs", type=int, default=min(os.cpu_count() or 1, 8))
    args = parser.parse_args()
    report(Image(*args.new, args.jobs), Image(*args.old, args.jobs), args.output)


if __name__ == "__main__":
    main()
