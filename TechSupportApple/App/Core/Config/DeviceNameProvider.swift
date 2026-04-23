import Foundation

enum DeviceNameProvider {
    static var defaultDeviceName: String {
        #if os(iOS)
        return "iPhone"
        #elseif os(macOS)
        return "Mac"
        #elseif os(watchOS)
        return "Apple Watch"
        #else
        return "Apple Client"
        #endif
    }
}
