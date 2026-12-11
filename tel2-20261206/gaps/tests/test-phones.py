#!/usr/bin/env python3
"""Test dwóch telefonów. Do uruchomienia przez Claude po przygotowaniu urządzeń."""
import argparse
import getpass
import re
import secrets
import shlex
import signal
import subprocess
import sys
import time
import xml.etree.ElementTree as ET
from urllib.parse import quote

LUMIA, INFINIX = ("<SERIAL>", "<SERIAL>")
NETWORK_GET = "get-allowed-network-types-for-users"
NETWORK_SET = "set-allowed-network-types-for-users"
ORANGE_USSD, ORANGE_VM = "*124*#", "*501"
STATES = re.compile(r"^\s*\[Call id=[^,]+, state=([A-Z_]+),", re.M)
V23_RIL_SHA256 = "d7b3c7f0174bd971829a06bb237b6f612f0b013aba6dc5cf6375bcb64b799c25"
ACTIVE = {"ACTIVE", "ON_HOLD", "HOLDING", "RINGING", "ANSWERED", "DIALING",
          "CONNECTING", "NEW", "SELECT_PHONE_ACCOUNT", "DISCONNECTING"}


class TestError(Exception):
    pass


def shell(device, *args, timeout=18, check=True):
    try:
        result = subprocess.run(["adb", "-s", device, "shell", shlex.join(map(str, args))],
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                encoding="utf-8", errors="replace", timeout=timeout)
    except (OSError, subprocess.TimeoutExpired):
        raise TestError("Nie można wykonać polecenia ADB lub minął limit czasu.") from None
    if check and result.returncode:
        raise TestError("Polecenie ADB zwróciło błąd.")
    return result.stdout.strip()


def wait_for(predicate, seconds):
    end = time.monotonic() + seconds
    while time.monotonic() < end:
        if predicate():
            return True
        time.sleep(1)
    return False


def need(condition, reason):
    if not condition:
        raise TestError(reason)


def states(device):
    dump = shell(device, "dumpsys", "telecom")
    need("mCalls:" in dump, "Brak czytelnej sekcji mCalls w Telecom.")
    live = re.search(r"^([ \t]*)mCalls:[ \t]*\n((?:.*\n?)*)", dump, re.M)
    if not live:
        return set()
    indent = len(live[1])
    rows = []
    for line in live[2].splitlines():
        if line.strip() and len(line) - len(line.lstrip()) <= indent:
            break
        rows.append(line)
    return set(STATES.findall("\n".join(rows))) & ACTIVE


def want(device, state, seconds):
    need(wait_for(lambda: state in states(device), seconds),
         f"Telecom nie osiągnął stanu {state}.")


def key(device, name):
    shell(device, "input", "keyevent", name)


def answer(device):
    want(device, "RINGING", 22)
    if device == INFINIX:
        key(device, "KEYCODE_CALL")
        # Na tym modelu samo CALL często nie odbiera. Unikaj podwójnego odbioru.
        if wait_for(lambda: "ACTIVE" in states(device), 2):
            return
        want(device, "RINGING", 3)
    key(device, "KEYCODE_HEADSETHOOK")
    want(device, "ACTIVE", 7)


def dial(device, destination):
    response = shell(device, "am", "start", "-a", "android.intent.action.CALL", "-d",
                     "tel:" + quote(destination, safe="+"))
    need("Error" not in response and "Exception" not in response,
         "Dialer odrzucił intencję CALL.")


def xml_nodes(device):
    tree = shell(device, "uiautomator", "dump", "/dev/tty", timeout=15)
    start, end = tree.find("<?xml"), tree.rfind("</hierarchy>")
    if start < 0:
        start = tree.find("<hierarchy")
    need(start >= 0 and end >= start, "Nie uzyskano drzewa dostępności Dialera.")
    try:
        return list(ET.fromstring(tree[start:end + len("</hierarchy>")]).iter("node"))
    except ET.ParseError:
        raise TestError("Nieczytelne drzewo dostępności Dialera.") from None


def xy(device, resource, labels=()):
    for node in xml_nodes(device):
        if node.get("package") != "com.android.dialer" or node.get("enabled") != "true":
            continue
        found = (any(node.get(a, "").casefold() in labels for a in ("text", "content-desc"))
                 if labels else node.get("resource-id", "").rsplit("/", 1)[-1] == resource)
        if not found:
            continue
        match = re.fullmatch(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", node.get("bounds", ""))
        if match:
            x1, y1, x2, y2 = map(int, match.groups())
            if x1 < x2 and y1 < y2:
                return ((x1 + x2) // 2, (y1 + y2) // 2)
    raise TestError("Nie znaleziono oczekiwanego przycisku w Dialerze.")


def since(device):
    timestamp = shell(device, "date", "+%m-%d %H:%M:%S.%N")
    need(bool(re.fullmatch(r"\d\d-\d\d \d\d:\d\d:\d\d\.\d{9}", timestamp)),
         "Nie można ustalić granicy logcat.")
    return timestamp[:-3]


def radio(device, start):
    return shell(device, "logcat", "-d", "-b", "radio", "-v", "threadtime", "-T", start,
                 timeout=25)


def ril_response(log, name):
    """Match the same RIL serial and successful RILJ response."""
    sent, done = set(), set()
    for line in log.splitlines():
        if "RILJ" not in line:
            continue
        match = re.search(r"\[(\d+)\]\s*([<>])\s*" + re.escape(name) + r"\b", line)
        if not match:
            continue
        serial, direction = match.groups()
        if direction == ">":
            sent.add(serial)
        elif not re.search(r"\b(?:error|exception|fail(?:ed|ure)?)\b", line[match.end():], re.I):
            done.add(serial)
    return bool(sent & done)


def dtmf(infinix_number):
    dial(LUMIA, infinix_number)
    answer(INFINIX)
    want(LUMIA, "ACTIVE", 8)
    key(LUMIA, "KEYCODE_WAKEUP")
    need("ACTIVE" in states(LUMIA), "Lumia opuściła ACTIVE przed DTMF.")
    shell(LUMIA, "input", "tap", *xy(LUMIA, "", ("klawiatura", "keypad")))
    time.sleep(1)
    x, y = xy(LUMIA, "two")
    start = since(LUMIA)
    shell(LUMIA, "input", "swipe", x, y, x, y, 220)
    need(wait_for(lambda: all(ril_response(radio(LUMIA, start), name)
                              for name in ("DTMF_START", "DTMF_STOP")), 10),
         "Nie potwierdzono obu odpowiedzi DTMF z RIL.")
    print("DTMF PASS RIL START/STOP. Odbiór tonu przez zdalną sieć wymaga próby IVR.")


def orange(slot):
    mccmnc = shell(LUMIA, "getprop", "gsm.sim.operator.numeric").split(",")
    need(len(mccmnc) > slot and mccmnc[slot] == "26003",
         "Dla tej próby wymagany jest aktywny SIM Orange PL.")


def waiting(lumia_number, slot):
    orange(slot)
    dial(LUMIA, ORANGE_VM)
    want(LUMIA, "ACTIVE", 25)
    start = since(LUMIA)
    dial(INFINIX, lumia_number)
    need(wait_for(lambda: {"ACTIVE", "RINGING"} <= states(LUMIA), 20),
         "Brak ACTIVE+RINGING. Sprawdź usługę połączenia oczekującego i czas trwania IVR.")
    answer(LUMIA)
    want(INFINIX, "ACTIVE", 8)
    need(wait_for(lambda: "ACTIVE" in states(LUMIA)
                  and bool({"ON_HOLD", "HOLDING"} & states(LUMIA)), 7),
         "Brak ACTIVE oraz ON_HOLD po odebraniu.")
    key(INFINIX, "KEYCODE_ENDCALL")
    need(wait_for(lambda: states(LUMIA) == {"ACTIVE"} and not states(INFINIX), 10),
         "Nie potwierdzono wznowienia poczty głosowej.")
    acknowledged = ril_response(radio(LUMIA, start), "REQUEST_SWITCH_WAITING_OR_HOLDING_AND_ACTIVE")
    print("Oczekujące PASS ACTIVE/RINGING/HOLD/wznowienie;"
          f" odpowiedź SWITCH w RIL={'tak' if acknowledged else 'brak w śladzie'}.")


def ussd(slot):
    orange(slot)
    start = since(LUMIA)
    dial(LUMIA, ORANGE_USSD)

    def has_result():
        log = radio(LUMIA, start)
        return ril_response(log, "SEND_USSD") and bool(re.search(r"< UNSOL_ON_USSD\b", log))

    need(wait_for(has_result, 35),
         "Brak potwierdzenia SEND_USSD lub wskazania USSD. Sprawdź taryfę i sieć.")
    print("USSD otrzymano odpowiedź i wskazanie RIL. Potwierdź saldo w UI i zamknij okno.")


def subid(device, override):
    raw = str(override) if override is not None else shell(
        device, "settings", "get", "global", "multi_sim_sms")
    need(bool(re.fullmatch(r"[1-9]\d{0,7}", raw)), "Brak jednoznacznego SMS subId.")
    return raw


def adn(sub):
    # IccProvider ignores projection. Count rows on the device so entries never cross ADB.
    query = shlex.join(("content", "query", "--uri", f"content://icc/adn/subId/{sub}",
                       "--projection", "_id"))
    awk = '/^Row: [0-9]+ / { n++ } /^No result found[.]$/ { empty=1 } ' \
          'END { if (n || empty) print n+0; else exit 1 }'
    result = shell(LUMIA, "sh", "-c", f"{query} 2>&1 | awk {shlex.quote(awk)}", timeout=35)
    need(bool(re.fullmatch(r"\d+", result)), "Nie można policzyć rekordów ADN.")
    print(f"ADN widoczne rekordy={result}. Dla pustej lub nieznanej SIM porównaj z widokiem importu.")


def sms_payload(device, sub, destination, parts, multipart=False):
    # Parcel: null string=-1, null typed PendingIntent=0, null typed list=-1.
    params = ["i32", sub, "s16", "com.android.shell", "i32", "-1",
              "s16", destination, "i32", "-1"]
    if multipart:
        params += ["i32", len(parts)]
        for part in parts:
            params += ["s16", part]
        params += ["i32", "-1", "i32", "-1"]
    else:
        params += ["s16", parts[0], "i32", "0", "i32", "0"]
    params += ["i32", "1", "i64", "0"]
    result = shell(device, "service", "call", "isms", 8 if multipart else 5, *params)
    need(bool(re.search(r"Result:\s*Parcel\(\s*00000000\b", result, re.I)),
         "Binder SMS: nie potwierdzono zgodnego ABI lub uprawnienia SEND_SMS.")


def receive(receiver, body):
    result = shell(receiver, "content", "query", "--uri", "content://sms/inbox", "--projection",
                   "_id", "--where", f"body='{body}'", check=False)
    return bool(re.search(r"^Row:\s+\d+\s+_id=\d+", result, re.M))


def sms(numbers, subscriptions):
    cases = [(False, False), (False, True), (True, False), (True, True)]
    for sender, receiver in ((LUMIA, INFINIX), (INFINIX, LUMIA)):
        label = "Lumia→Infinix" if sender == LUMIA else "Infinix→Lumia"
        for multipart, unicode in cases:
            if multipart and sender == INFINIX:
                continue  # Transaction 8 was verified against the 12L source only.
            token = "T2-" + secrets.token_hex(4)
            pattern = "Zażółć gęślą jaźń " if unicode else "The quick brown fox "
            size = 55 if unicode else 100
            parts = [token + " " + (pattern * 8)[:size - len(token) - 1]]
            if multipart:
                parts += [(pattern * 8)[:size] + "END"]
            sms_payload(sender, subscriptions[sender], numbers[receiver], parts, multipart)
            delivery = wait_for(lambda: receive(receiver, "".join(parts)), 28)
            print(f"SMS {label} {'wieloczęściowy' if multipart else 'pojedynczy'} "
                  f"{'Unicode' if unicode else 'GSM7'} {token} "
                  f"{'PASS cała treść' if delivery else 'sprawdź prywatnie odebraną treść w UI'}.")


def exact_mask(slot):
    raw = shell(LUMIA, "cmd", "phone", NETWORK_GET, "-s", slot, "--raw", check=False)
    if re.fullmatch(r"1[01]{0,62}", raw):
        return raw
    # v23 stock, if the SIM info provider permits shell to read the USER reason.
    raw = shell(LUMIA, "content", "query", "--uri", "content://telephony/siminfo",
                "--projection", "sim_id:allowed_network_types_for_reasons",
                "--where", f"sim_id={slot}", check=False)
    rows = [line for line in raw.splitlines() if line.startswith("Row:")]
    if len(rows) == 1:
        match = re.search(r"(?:allowed_network_types_for_reasons=|,)\s*user=(\d+)\b", rows[0])
        if match and 0 < int(match[1]) < 2**63:
            return f"{int(match[1]):b}"
    raise TestError("Nie odczytano dokładnej maski USER. Zainstaluj poprawkę --raw.")


def set_mask(slot, mask):
    result = shell(LUMIA, "cmd", "phone", NETWORK_SET, "-s", slot, mask, timeout=25)
    need(result == NETWORK_SET + " completed", "Android nie zaakceptował maski USER.")
    need(exact_mask(slot) == mask, "Odczytana maska USER różni się od zadanej.")


def radio_state(slot):
    dump = shell(LUMIA, "dumpsys", "telephony.registry")
    block = re.search(rf"^\s*Phone Id={slot}\s*$([\s\S]*?)(?=^\s*Phone Id=|^\S|\Z)",
                      dump, re.M)
    need(block is not None, "Nie znaleziono slotu w telephony.registry.")
    return block[1]


def registration(slot, tech):
    block = radio_state(slot)
    entries = re.findall(r"registrationState=(HOME|ROAMING)\b[^}]*?"
                         r"accessNetworkTechnology=([A-Z_0-9]+)", block)
    return any(rat in tech for _, rat in entries)


def verified_volatile_ril(expected):
    if not expected or not re.fullmatch(r"[a-f0-9]{64}", expected):
        return False
    result = shell(LUMIA, "sha256sum", "/vendor/lib64/libril-qc-qmi-1.so").split()
    return bool(result and expected != V23_RIL_SHA256 and result[0] == expected)


def modes(slot, verified_sha):
    original = exact_mask(slot)
    print(f"Oryginalna maska USER slot {slot} = {original}.", flush=True)
    if not verified_volatile_ril(verified_sha):
        print("POMINIĘTO zmianę LTE/3G/2G. Brak zweryfikowanego ulotnego RIL.")
        info(slot)
        return
    try:
        for label, network_types, tech in (
            ("LTE", (13,), {"LTE", "LTE_CA"}),
            ("3G", (3, 8, 9, 10, 15), {"UMTS", "HSDPA", "HSUPA", "HSPA", "HSPAP"}),
            ("2G", (1, 2, 16), {"GPRS", "EDGE", "GSM"}),
        ):
            mask = format(sum(1 << (network - 1) for network in network_types), "b")
            start = since(LUMIA)
            set_mask(slot, mask)
            registered = wait_for(lambda: registration(slot, tech), 60)
            ack = ril_response(radio(LUMIA, start), "SET_PREFERRED_NETWORK_TYPE")
            print(f"{label} maska potwierdzona; rejestracja={registered}; odpowiedź RIL={ack}.")
    finally:
        set_mask(slot, original)
        print("Maskę USER Lumii przywrócono i odczytano ponownie.")


def info(slot):
    block = radio_state(slot)
    for name in ("mCellBandwidths", "mPhysicalChannelConfigs", "mTelephonyDisplayInfo"):
        match = re.search(rf"{name}=(\[[\d, ]*\]|TelephonyDisplayInfo\s*\{{[^}}]*\}})", block)
        if match:
            # TelephonyDisplayInfo is numeric/enumerated technology, not subscriber identity.
            print(name, match[1])
    for key in ("rsrp", "rsrq", "rssnr", "mChannelNumber"):
        match = re.search(rf"\b{key}=(-?\d+)\b", block)
        if match and abs(int(match[1])) < 2**31 - 1:
            print(key, match[1])
    ecc = shell(LUMIA, "getprop", "ril.ecclist" + (str(slot) if slot else "")).split(",")
    print("ECC legacy rozpoznana obecność 112 w źródle:", "112" in ecc)
    print("Hotspot pozostawiono do próby w Ustawieniach z właścicielem.")


def snapshot(device):
    return {key: shell(device, "settings", "get", "global", key) for key in
            ("airplane_mode_on", "wifi_on", "mobile_data", "data_roaming", "bluetooth_on",
             "preferred_network_mode", "multi_sim_sms", "multi_sim_voice_call",
             "multi_sim_data_call")}


def cleanup_calls():
    for device in (INFINIX, LUMIA):
        try:
            if states(device):
                key(device, "KEYCODE_ENDCALL")
            if not wait_for(lambda: not states(device), 8):
                print("Telecom nadal ma rozmowę. Zakończ ją w UI przed kolejną próbą.")
        except TestError:
            print("Sprawdź ręcznie zakończenie rozmów na obu telefonach.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("case", choices=("info", "dtmf", "waiting", "ussd", "adn", "sms",
                                         "modes", "restore"))
    parser.add_argument("--slot", type=int, choices=(0, 1), default=0)
    parser.add_argument("--lumia-sub", type=int)
    parser.add_argument("--infinix-sub", type=int)
    parser.add_argument("--verified-volatile-ril-sha256",
                        help="SHA-256 odrębnego RIL po weryfikacji ulotnej zmiany NAS")
    parser.add_argument("--mask", help="Pierwotna maska binarna do trybu restore")
    args = parser.parse_args()
    saved = snapshot(INFINIX)
    snapshot(LUMIA)
    test_call = args.case in ("dtmf", "waiting")
    call_started = False
    try:
        if args.case in ("dtmf", "waiting", "ussd", "modes"):
            need(not states(LUMIA) and not states(INFINIX), "Oba telefony muszą być bez rozmów.")
        if args.case in ("dtmf", "waiting", "ussd"):
            need(args.slot == 0, "Próba głosowa używa domyślnych kont obu telefonów; wybierz slot 0.")
        numbers = {}
        if test_call or args.case == "sms":
            need(sys.stdin.isatty(), "Numery można wprowadzić tylko w terminalu bez echa.")
            for device, label in ((LUMIA, "Lumii"), (INFINIX, "Infinixa")):
                if args.case == "waiting" and device == INFINIX:
                    continue
                if args.case == "dtmf" and device == LUMIA:
                    continue
                number = getpass.getpass(f"Numer {label} w formacie E.164 (ukryty): ")
                need(bool(re.fullmatch(r"\+[1-9]\d{7,14}", number)), "Nieprawidłowy format numeru.")
                numbers[device] = number
            if args.case == "sms":
                need(len(set(numbers.values())) == 2, "Wymagane są dwa różne numery testowe.")
        if test_call:
            need(not states(LUMIA) and not states(INFINIX), "W trakcie przygotowania przyszła rozmowa.")
            call_started = True
        if args.case == "dtmf":
            dtmf(numbers[INFINIX])
        elif args.case == "waiting":
            waiting(numbers[LUMIA], args.slot)
        elif args.case == "ussd":
            ussd(args.slot)
        elif args.case == "adn":
            adn(subid(LUMIA, args.lumia_sub))
        elif args.case == "sms":
            sms(numbers, {LUMIA: subid(LUMIA, args.lumia_sub),
                          INFINIX: subid(INFINIX, args.infinix_sub)})
        elif args.case == "modes":
            modes(args.slot, args.verified_volatile_ril_sha256)
        elif args.case == "restore":
            need(verified_volatile_ril(args.verified_volatile_ril_sha256),
                 "Przywrócenie wymaga tego samego zweryfikowanego ulotnego RIL.")
            need(bool(re.fullmatch(r"1[01]{0,62}", args.mask or "")), "Brak poprawnej maski kopii.")
            exact_mask(args.slot)
            need(not states(LUMIA), "Zakończ rozmowę na Lumii przed przywróceniem maski.")
            set_mask(args.slot, args.mask)
            print("Maska USER przywrócona.")
        else:
            info(args.slot)
    finally:
        if call_started:
            cleanup_calls()
        try:
            if snapshot(INFINIX) != saved:
                print("Ustawienia Infinixa zmieniły się podczas próby. Sprawdź je z właścicielem.")
            else:
                print("Ustawienia Infinixa zgodne z odczytem początkowym.")
        except TestError:
            print("Nie można porównać ustawień Infinixa po próbie.")


if __name__ == "__main__":
    def interrupted(_signal, _frame):
        raise KeyboardInterrupt

    signal.signal(signal.SIGTERM, interrupted)
    try:
        main()
    except TestError as error:
        print(f"PRÓBA NIEPOTWIERDZONA. {error}", file=sys.stderr)
        sys.exit(1)
    except KeyboardInterrupt:
        print("Próba przerwana.", file=sys.stderr)
        sys.exit(130)
    except Exception:
        print("Nieoczekiwany błąd skryptu. Dane odpowiedzi urządzeń pominięto.", file=sys.stderr)
        sys.exit(2)
