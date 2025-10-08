import Foundation
import Network
import Combine

@available(iOS 13.0, *)
@MainActor
public class PingTool: ObservableObject {
    
    @Published public private(set) var lastPingedHost: String? = nil
    @Published public private(set) var isReachable: Bool = false
    @Published public private(set) var pingInterval: Int = -1
    @Published public private(set) var isPinging: Bool = false
    
    private var connection: NWConnection?
    public init() {}

    public func sendPing(to host: String, customPort: Int = 443) {
        guard !isPinging, !host.isEmpty else { return }

        isPinging = true
        isReachable = false
        pingInterval = -1
        lastPingedHost = host

        let nwHost = NWEndpoint.Host(host)
        // DÜZELTME: Port 80 yerine 443 (HTTPS) kullan
        let port: NWEndpoint.Port = NWEndpoint.Port(rawValue: UInt16(customPort))!
        
        connection = NWConnection(host: nwHost, port: port, using: .tcp)
        let startTime = DispatchTime.now()

        connection?.stateUpdateHandler = { [weak self] state in
            DispatchQueue.main.async {
                guard let self = self, self.lastPingedHost == host else { return }
                
                switch state {
                case .ready:
                    let endTime = DispatchTime.now()
                    let nanos = endTime.uptimeNanoseconds - startTime.uptimeNanoseconds
                    let ms = Int((Double(nanos) / 1_000_000.0).rounded())
                    
                    self.pingInterval = ms
                    self.isReachable = true
                    self.isPinging = false
                    self.connection?.cancel()

                case .failed, .cancelled:
                    // Sadece ping devam ediyorsa durumu güncelle (zaman aşımı tarafından zaten güncellenmemişse)
                    if self.isPinging {
                        self.isReachable = false
                        self.isPinging = false
                    }
                    self.connection?.cancel()

                default:
                    break
                }
            }
        }

        connection?.start(queue: .global(qos: .userInitiated))

        // DÜZELTME: Daha sağlam zaman aşımı mantığı
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            if self?.isPinging == true && self?.lastPingedHost == host {
                self?.connection?.cancel()
                self?.isReachable = false
                self?.isPinging = false
            }
        }
    }
}
