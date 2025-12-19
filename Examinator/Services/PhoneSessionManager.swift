import WatchConnectivity
import os

final class PhoneSessionManager: NSObject, WCSessionDelegate {
    static let shared = PhoneSessionManager()
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "app", category: "WCSession")

    private override init() {
        super.init()
        guard WCSession.isSupported() else {
            logger.error("WCSession not supported on this device")
            return
        }
        let session = WCSession.default
        session.delegate = self
        session.activate()
        logger.log("WCSession activate called")
    }

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if let e = error {
            logger.error("activationDidCompleteWith error: \(String(describing: e))")
        } else {
            logger.log("activationDidCompleteWith state: \(activationState.rawValue)")
        }
    }

    #if os(iOS)
    func sessionDidBecomeInactive(_ session: WCSession) {
        logger.log("sessionDidBecomeInactive")
    }
    func sessionDidDeactivate(_ session: WCSession) {
        logger.log("sessionDidDeactivate -> activate again")
        WCSession.default.activate()
    }
    #endif

    func sessionReachabilityDidChange(_ session: WCSession) {
        logger.log("reachability changed: isReachable=\(session.isReachable)")
    }

    func session(_ session: WCSession, didFinish fileTransfer: WCSessionFileTransfer, error: Error?) {
        if let e = error {
            logger.error("fileTransfer finished with error: \(String(describing: e))")
        } else {
            logger.log("fileTransfer finished successfully: \(fileTransfer)")
        }
    }
}
