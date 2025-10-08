
# PingTool

[![Swift](https://img.shields.io/badge/Swift-6.0%2B-orange.svg)](https://swift.org)
[![Platform](https://img.shields.io/badge/platform-iOS%2013%2B-blue.svg)](https://developer.apple.com/ios)
[![License](https://img.shields.io/badge/license-MIT-lightgrey.svg)](https://opensource.org/licenses/MIT)

PingTool is a lightweight, modern Swift package designed to check network reachability for a given host. It leverages Apple's `Network.framework` to perform a quick TCP connection test, providing a SwiftUI-friendly way to monitor server status.

Instead of using traditional ICMP pings (which are not publicly available on iOS), this tool attempts to establish a TCP connection to port 80 and measures the time it takes. This provides a reliable indicator of a host's reachability and responsiveness.

## ✨ Features

* **✅ SwiftUI Ready**: Conforms to `ObservableObject` for seamless UI integration and real-time updates.
* **🚀 Modern & Lightweight**: Built with the latest `Network.framework` and has zero external dependencies.
* **📊 Real-time State**: Publishes connection status (`isReachable`), latency (`pingInterval`), and the current pinging state (`isPinging`).
* **🔧 Flexible**: Check any host on-demand with a simple function call.

## 📋 Requirements

* iOS 13.0+
* Xcode 15.0+
* Swift 6.0+

## 📦 Installation

You can add PingTool to your Xcode project using the Swift Package Manager.

1.  In Xcode, select **File > Add Packages...**
2.  Enter the repository URL: `https://github.com/yourusername/PingTool.git` (Replace with your actual GitHub repository URL).
3.  Choose the version rules and add the package to your desired target.

## 🚀 Usage

`PingTool` is designed to be incredibly simple to use, especially with SwiftUI.

1.  Import `PingTool` in your Swift file.
2.  Create an instance of the `PingTool` class in your view, preferably using the `@StateObject` property wrapper to tie its lifecycle to the view.
3.  Call the `sendPing(to: String)` method to initiate a check. The view will automatically re-render as the `@Published` properties of the `pinger` object change.

### SwiftUI Example

Here is a complete `ContentView` example that demonstrates how to use `PingTool` to create a simple network utility screen.

```swift
import SwiftUI
import PingTool // Don't forget to import the package

struct ContentView: View {
    @StateObject private var pinger = PingTool()
    @State private var hostToPing: String = "google.com" // A default host

    var body: some View {
        VStack(spacing: 20) {
            TextField("Enter host or IP", text: $hostToPing)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .autocapitalization(.none)
                .disableAutocorrection(true)
            
            Button("Ping") {
                // Call the sendPing function with the user-provided host
                pinger.sendPing(to: hostToPing)
            }
            .disabled(pinger.isPinging || hostToPing.isEmpty)
            .buttonStyle(.borderedProminent)

            Divider()

            // Display the results based on the pinger's state
            if let pingedHost = pinger.lastPingedHost {
                Text("Result for: \(pingedHost)")
                    .font(.headline)
            }
            
            if pinger.isPinging {
                ProgressView()
                Text("Pinging...")
                    .foregroundColor(.secondary)
            } else if pinger.lastPingedHost != nil { // Only show a result after the first ping
                if pinger.isReachable {
                    Text("✅ Reachable")
                        .font(.title2)
                        .foregroundColor(.green)
                    Text("Time: \(pinger.pingInterval) ms")
                        .foregroundColor(.secondary)
                } else {
                    Text("❌ Unreachable")
                        .font(.title2)
                        .foregroundColor(.red)
                }
            }
        }
        .padding()
    }
}
```

## API Overview

### `PingTool` Class
The main class that conforms to `ObservableObject`.

#### **Initializer**
* `public init()`: Creates a new instance of the tool.

#### **Methods**
* `public func sendPing(to host: String)`: Starts a connectivity check to the specified host.

#### **Published Properties**
These properties can be observed by your SwiftUI views.
* `@Published public private(set) var lastPingedHost: String?`: The hostname or IP address of the last ping attempt.
* `@Published public private(set) var isReachable: Bool`: `true` if the host was successfully reached, otherwise `false`.
* `@Published public private(set) var pingInterval: Int`: The latency in milliseconds for a successful connection. `-1` if the ping failed or is in progress.
* `@Published public private(set) var isPinging: Bool`: `true` when a check is currently in progress.

## 📄 License

This project is licensed under the MIT License. See the `LICENSE` file for details.
