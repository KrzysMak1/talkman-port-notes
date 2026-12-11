#!/usr/bin/env python3
"""Exercise the actual two RIL.java method bodies with controlled HAL callbacks."""
from pathlib import Path
import subprocess
import sys
import tempfile

source = Path(sys.argv[1]).read_text()
methods = []
for name in ("setDataProfile", "setLinkCapacityReportingCriteria"):
    start = source.index(f"    public void {name}(")
    end = source.index("\n    }", start) + len("\n    }")
    methods.append(source[start:end])

fixture = """
import java.util.ArrayList;
import java.util.Arrays;

class Replay {
    static final int REQUEST_NOT_SUPPORTED = 6;
    static final int RIL_REQUEST_SET_DATA_PROFILE = 128;
    static final int RIL_REQUEST_SET_LINK_CAPACITY_REPORTING_CRITERIA = 100;
    static final int RADIO_HAL_VERSION_1_2 = 12, RADIO_HAL_VERSION_1_4 = 14,
            RADIO_HAL_VERSION_1_5 = 15;
    static final boolean RILJ_LOGD = false;
    static final Object mRILDefaultWorkSource = null;
    static class HalVersion {
        int n;
        HalVersion(int n) { this.n = n; }
        boolean greaterOrEqual(int v) { return n >= v; }
        boolean less(int v) { return n < v; }
    }
    static class AccessNetworkType { static final int NGRAN = 6; }
    static class RemoteException extends Exception {}
    static class CommandException {
        static int fromRilErrno(int e) { return e; }
    }
    static class Message {
        int sends, error;
        void sendToTarget() { sends++; }
    }
    static class AsyncResult {
        static void forMessage(Message m, Object ignored, Integer error) {
            m.error = error == null ? 0 : error;
        }
    }
    static class DataProfile {
        boolean persistent;
        DataProfile(boolean persistent) { this.persistent = persistent; }
        boolean isPersistent() { return persistent; }
    }
    record RILRequest(int mSerial, int mRequest) { String serialString() { return ""; } }
    static class IRadio {
        int sent, count;
        void setDataProfile(int s, ArrayList<?> items, boolean r) throws RemoteException {
            sent++; count = items.size();
        }
        void setDataProfile_1_4(int s, ArrayList<?> items) throws RemoteException {
            setDataProfile(s, items, false);
        }
        void setDataProfile_1_5(int s, ArrayList<?> items) throws RemoteException {
            setDataProfile(s, items, false);
        }
        void setLinkCapacityReportingCriteria(int s, int a, int b, int c, Object d, Object e, int ran)
                throws RemoteException { sent++; }
        void setLinkCapacityReportingCriteria_1_5(int s, int a, int b, int c, Object d, Object e,
                int ran) throws RemoteException { sent++; }
    }

    HalVersion mRadioVersion = new HalVersion(11);
    IRadio proxy = new IRadio();
    int allocations;
    IRadio getRadioProxy(Message m) { return proxy; }
    RILRequest obtainRequest(int req, Message m, Object ws) { return new RILRequest(++allocations, req); }
    Object convertToHalDataProfile10(DataProfile dp) { return dp; }
    Object convertToHalDataProfile14(DataProfile dp) { return dp; }
    Object convertToHalDataProfile15(DataProfile dp) { return dp; }
    Object primitiveArrayToArrayList(int[] a) { return a; }
    int convertAntToHalAnt(int ran) { return ran; }
    String requestToString(int req) { return ""; }
    void riljLog(String s) {}
    void riljLoge(String s) {}
    void handleRadioProxyExceptionForRR(RILRequest rr, String op, Exception e) {
        throw new AssertionError(op, e);
    }

    static void check(boolean ok, String label) {
        if (!ok) throw new AssertionError(label);
    }

    public static void main(String[] args) {
        Replay r = new Replay();
        Message m = new Message();
        switch (args[0]) {
            case "legacy-lce" -> {
                r.setLinkCapacityReportingCriteria(0, 0, 0, null, null, 1, m);
                check(m.sends == 1 && m.error == 6 && r.allocations == 0, args[0]);
                r.setLinkCapacityReportingCriteria(0, 0, 0, null, null, 1, null);
                check(r.allocations == 0, "null callback");
            }
            case "legacy-profile" -> {
                r.setDataProfile(new DataProfile[] {new DataProfile(false)}, false, m);
                check(m.sends == 1 && m.error == 0 && r.allocations == 0, args[0]);
                r.setDataProfile(new DataProfile[0], false, null);
                check(r.allocations == 0, "null callback");
                r.setDataProfile(new DataProfile[] {new DataProfile(true), new DataProfile(false)},
                        false, m);
                check(r.allocations == 1 && r.proxy.sent == 1 && r.proxy.count == 1, "persistent");
            }
            case "modern" -> {
                r.mRadioVersion = new HalVersion(12);
                r.setLinkCapacityReportingCriteria(0, 0, 0, null, null, 1, m);
                check(r.allocations == 1 && r.proxy.sent == 1 && m.sends == 0, "1.2 LCE");
                r.setLinkCapacityReportingCriteria(0, 0, 0, null, null, 6, m);
                check(r.allocations == 1 && m.sends == 1 && m.error == 6, "1.2 NGRAN");
                r.mRadioVersion = new HalVersion(14);
                r.setDataProfile(new DataProfile[0], false, m);
                check(r.allocations == 2 && r.proxy.sent == 2 && r.proxy.count == 0, "1.4 profile");
                r.mRadioVersion = new HalVersion(15);
                r.setLinkCapacityReportingCriteria(0, 0, 0, null, null, 6, m);
                r.setDataProfile(new DataProfile[] {new DataProfile(false)}, true, m);
                check(r.allocations == 4 && r.proxy.sent == 4 && r.proxy.count == 1, "1.5");
            }
        }
        System.out.println("PASS " + args[0]);
    }
"""
body = "\n".join(methods)
for version in ("V1_0", "V1_2", "V1_4", "V1_5"):
    package = "android.hardware.radio." + version
    body = body.replace(package + ".IRadio", "IRadio")
    body = body.replace(package + ".DataProfileInfo", "Object")
body = body.replace("ArrayList<DataProfileInfo>", "ArrayList<Object>")
with tempfile.TemporaryDirectory(dir=Path(__file__).resolve().parent) as tmp:
    path = Path(tmp) / "Replay.java"
    path.write_text(fixture + body + "\n}")
    subprocess.run(["javac", str(path)], check=True)
    results = [subprocess.run(["java", "-cp", tmp, "Replay", test]).returncode
               for test in ("legacy-lce", "legacy-profile", "modern")]
    sys.exit(any(results))
