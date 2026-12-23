#!/bin/bash
set -eu
cd "$(dirname "$0")"/..
D=$PWD
R=$(realpath ../../..)
export HOME=$D/build JAVA_TOOL_OPTIONS="-Duser.home=$D/build"
cp -r "$R"/ghidra/lumia_drivers.{gpr,rep} build/
~<USER>/.local/opt/ghidra_12.2_PUBLIC/support/analyzeHeadless "$D/build" lumia_drivers -process qccamrearsensor_primarySMIApp8992.sys -readOnly -noanalysis -scriptPath "$R/scripts" -postScript ExportDecomp.java "$D/decomp" "$D/scripts/spec"
