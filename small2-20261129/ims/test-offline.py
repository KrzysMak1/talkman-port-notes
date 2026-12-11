#!/usr/bin/env python3
"""Run the lifecycle regression against Java methods from the tree (or a staged tree)."""

from pathlib import Path
import re
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
BRIDGE = Path("android-19/device/msft/talkman/ims/TalkmanImsBridge"
              "/src/org/lineageos/talkman/ims/TalkmanImsService.java")
CONNECTION = Path("android-19/frameworks/opt/net/ims/src/java/com/android/ims"
                  "/MmTelFeatureConnection.java")


def method(source, name, indent, required=True):
    for declaration in re.finditer(rf"^ {{{indent}}}(?:private|public|protected) .*",
                                   source, re.MULTILINE):
        if not re.search(rf"\b{name}\(", declaration[0]):
            continue
        end = source.index("\n" + " " * indent + "}\n", declaration.start())
        return source[declaration.start():end + indent + 2]
    if required:
        raise ValueError(f"Missing method: {name}")
    return ""


root = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else ROOT
bridge = (root / BRIDGE).read_text()
connection = (root / CONNECTION).read_text()
java = r"""
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.List;
import java.util.Queue;

public class ImsLifecycleTest {
    interface PendingIntent {}
    interface IImsRegistrationListener {}
    interface IImsFeatureStatusCallback { void notifyStatus(int state); }
    interface IBinder {}

    static final int STATE_INITIALIZING = 1;
    static final int STATE_READY = 2;

    // Models the main Handler shared by the local bridge and ImsResolver, and the
    // repository callback that reads the current state at delivery time.
    static class BridgeBase {
        final Queue<Runnable> queue = new ArrayDeque<>();
        IImsFeatureStatusCallback callback;
        int state;
        void setFeatureState(int next) {
            if (state == next) return;
            state = next;
            if (callback != null) callback.notifyStatus(next);
        }
        public void addImsFeatureStatusCallback(IImsFeatureStatusCallback next) {
            next.notifyStatus(state);
            callback = next;
        }
    }

    static final class Bridge extends BridgeBase {
        final class Handler {
            void post(Runnable task) { queue.add(task); }
            void removeCallbacks(Runnable task) { queue.removeIf(task::equals); }
        }
        final Handler mHandler = new Handler();
        final Runnable mRefresh = this::refresh;
        boolean mRemoved;
        boolean mStatusCallbackRegistered;
        Boolean mEnableRequested;
        boolean mEnablePending;
        int mSessionId;
        int mNextSessionId;
        int vendorOpens;
        int vendorCloses;
        boolean vendorOpen;
        PendingIntent mIncomingCall;
        IImsRegistrationListener mInitialListener;
        final List<IImsRegistrationListener> listeners = new ArrayList<>();
        void refresh() {
            if (mSessionId != 0 && !vendorOpen) {
                vendorOpen = true;
                vendorOpens++;
            }
            setFeatureState(STATE_READY);
        }
        void addRegistrationListener(IImsRegistrationListener listener) {
            listeners.add(listener);
        }
        void removeRegistrationListener(IImsRegistrationListener listener) {
            listeners.remove(listener);
        }
        public void endSession(int id) {
            if (id == 0 || id != mSessionId) return;
            removeRegistrationListener(mInitialListener);
            mSessionId = 0;
            if (vendorOpen) vendorCloses++;
            vendorOpen = false;
        }
        /* BRIDGE METHODS */
    }

    static final class RemoteException extends Exception {}
    static final class MmTelFeature { interface Listener {} }
    interface IImsMultiEndpoint {}
    interface ImsExternalCallStateListener {}
    interface ImsEcbmStateListener {}
    static final class ImsMultiEndpoint {
        ImsMultiEndpoint(IImsMultiEndpoint endpoint) {}
        void setExternalCallStateListener(ImsExternalCallStateListener listener)
                throws RemoteException {}
    }
    static final class ImsEcbm {
        void setEcbmStateListener(ImsEcbmStateListener listener) throws RemoteException {
            throw new RemoteException();
        }
    }
    static final class Log {
        static void w(String tag, String message) {}
    }
    static final class Connection {
        static final String TAG = "test";
        final int mSlotId = 0;
        final Object mLock = new Object();
        final IBinder mBinder = new IBinder() {};
        BinderAccessState<ImsEcbm> mEcbm =
                new BinderAccessState<>(BinderAccessState.STATE_NOT_SUPPORTED);
        BinderAccessState<ImsMultiEndpoint> mMultiEndpoint =
                new BinderAccessState<>(BinderAccessState.STATE_NOT_SET);
        MmTelFeature.Listener mMmTelFeatureListener;
        boolean isBinderAlive() { return true; }
        void checkServiceIsReady() throws RemoteException {}
        Connection getServiceInterface(IBinder binder) { return this; }
        void setListener(MmTelFeature.Listener listener) throws RemoteException {}
        IImsMultiEndpoint getMultiEndpointInterface() throws RemoteException { return null; }
        /* CONNECTION METHODS */
    }

    static void testStartup(boolean earlyEnable) {
        Bridge bridge = new Bridge();
        List<Integer> statuses = new ArrayList<>();
        bridge.onFeatureReady();
        if (earlyEnable) bridge.requestEnable(true);
        bridge.queue.add(() -> statuses.add(bridge.state));
        bridge.addImsFeatureStatusCallback(state -> bridge.queue.add(() -> statuses.add(state)));
        while (!bridge.queue.isEmpty()) bridge.queue.remove().run();
        if (!statuses.equals(List.of(1, 1, 2))) {
            throw new AssertionError("expected INITIALIZING, INITIALIZING, READY; got " + statuses);
        }
    }

    static void testSession() {
        Bridge bridge = new Bridge();
        PendingIntent incoming = new PendingIntent() {};
        IImsRegistrationListener oldListener = new IImsRegistrationListener() {};
        IImsRegistrationListener newListener = new IImsRegistrationListener() {};
        int id = bridge.startSession(incoming, oldListener);
        if (bridge.startSession(incoming, newListener) != id
                || bridge.vendorOpens != 1 || bridge.vendorCloses != 0
                || !bridge.listeners.equals(List.of(newListener))) {
            throw new AssertionError("reattaching the same client replaced the vendor session");
        }
        if (bridge.startSession(new PendingIntent() {}, oldListener) == id
                || bridge.vendorOpens != 2 || bridge.vendorCloses != 1
                || !bridge.listeners.equals(List.of(oldListener))) {
            throw new AssertionError("a different incoming intent must replace the session");
        }
    }

    static void testCloseAndReopen() throws Exception {
        Connection connection = new Connection();
        connection.setMultiEndpointInterface(null);
        try {
            connection.setMultiEndpointInterface(null);
            throw new AssertionError("duplicate open without close must still fail");
        } catch (IllegalStateException expected) {}
        connection.closeConnection();
        connection.setMultiEndpointInterface(null);
        if (connection.mEcbm.getState() != Connection.BinderAccessState.STATE_NOT_SET) {
            throw new AssertionError("close must also clear unsupported ECBM");
        }
    }

    static void testCloseAfterVendorDeath() throws Exception {
        Connection connection = new Connection();
        connection.mEcbm = Connection.BinderAccessState.of(new ImsEcbm());
        connection.setMultiEndpointInterface(null);
        connection.closeConnection();
        connection.setMultiEndpointInterface(null);
        if (connection.mEcbm.getState() != Connection.BinderAccessState.STATE_NOT_SET) {
            throw new AssertionError("dead ECBM binder left stale state after close");
        }
    }

    public static void main(String[] args) throws Exception {
        switch (args[0]) {
            case "startup": testStartup(false); break;
            case "earlyEnable": testStartup(true); break;
            case "session": testSession(); break;
            case "close": testCloseAndReopen(); break;
            case "closeAfterDeath": testCloseAfterVendorDeath(); break;
            default: throw new AssertionError(args[0]);
        }
        System.out.println("PASS " + args[0]);
    }
}
"""
bridge_names = ("onFeatureReady", "addImsFeatureStatusCallback", "startSession",
                "requestEnable")
bridge_methods = "\n".join(method(bridge, name, 8, required=name != bridge_names[1])
                           for name in bridge_names)
state_class = re.search(r"(?ms)^    private static final class BinderAccessState.*?^    }",
                        connection)[0]
connection_methods = "\n".join([state_class, method(connection, "closeConnection", 4),
                                method(connection, "setMultiEndpointInterface", 4)])
java = java.replace("/* BRIDGE METHODS */", bridge_methods)
java = java.replace("/* CONNECTION METHODS */", connection_methods)

with tempfile.TemporaryDirectory(prefix=".test-", dir=HERE) as directory:
    source = Path(directory) / "ImsLifecycleTest.java"
    source.write_text(java)
    subprocess.run(["javac", "--release", "11", "-d", directory, str(source)], check=True)
    results = [subprocess.run(["java", "-cp", directory, "ImsLifecycleTest", name])
               for name in ("startup", "earlyEnable", "session", "close", "closeAfterDeath")]
    sys.exit(any(result.returncode for result in results))
