// Architecture: PortsAndAdapters
// Layer: Data

import Foundation
import Network
import Combine

@MainActor
final class NetworkPTRMonitor: ObservableObject, @unchecked Sendable {
    @Published private(set) var isPTROnline = true
    @Published private(set) var connectionPTRDescription = "正在检查网络"

    private let monitorPTRValue = NWPathMonitor()
    private let queuePTRValue = DispatchQueue(label: "ptr.network.monitor")

    init() {
        monitorPTRValue.pathUpdateHandler = { [weak self] pathPTRValue in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.isPTROnline = pathPTRValue.status == .satisfied
                if pathPTRValue.status == .satisfied {
                    self.connectionPTRDescription = pathPTRValue.isExpensive ? "已连接（蜂窝网络）" : "网络已连接"
                } else {
                    self.connectionPTRDescription = "无网络连接"
                }
            }
        }
        monitorPTRValue.start(queue: queuePTRValue)
    }

    deinit {
        monitorPTRValue.cancel()
    }
}
