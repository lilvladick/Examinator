import WatchConnectivity
import os
import Combine

final class PhoneSessionManager: NSObject, WCSessionDelegate {

    static let shared = PhoneSessionManager()

    private let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "app",
        category: "WCSession"
    )

    @Published private(set) var isActivated: Bool = false
    @Published private(set) var statusMessage: String? = nil

    private override init() {
        super.init()
    }

    func activateIfNeeded() {
        guard WCSession.isSupported() else {
            statusMessage = "WatchConnectivity не поддерживается"
            logger.error("WCSession not supported")
            return
        }

        let session = WCSession.default
        session.delegate = self

        if session.activationState == .activated {
            isActivated = true
            statusMessage = "Сессия с Apple Watch установлена"
            logger.log("WCSession already activated")
        } else {
            session.activate()
            logger.log("WCSession activate called")
        }
    }

    func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        DispatchQueue.main.async {
            if let e = error {
                self.logger.error("activation error: \(e.localizedDescription)")
                self.statusMessage = "Ошибка сессии: \(e.localizedDescription)"
            } else if activationState == .activated {
                self.isActivated = true
                self.statusMessage = "Сессия с Apple Watch установлена"
                self.logger.log("activation completed successfully")
            }
        }
    }

    #if os(iOS)
    func sessionDidBecomeInactive(_ session: WCSession) {
        logger.log("sessionDidBecomeInactive")
    }

    func sessionDidDeactivate(_ session: WCSession) {
        logger.log("sessionDidDeactivate -> reactivating")
        WCSession.default.activate()
    }
    #endif

    func sessionReachabilityDidChange(_ session: WCSession) {
        logger.log("reachability changed: \(session.isReachable)")
    }

    func session(
        _ session: WCSession,
        didFinish fileTransfer: WCSessionFileTransfer,
        error: Error?
    ) {
        if let e = error {
            logger.error("fileTransfer error: \(e.localizedDescription)")
        } else {
            logger.log("fileTransfer finished successfully")
        }
    }
}
