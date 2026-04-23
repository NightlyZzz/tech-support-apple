import Foundation

struct AppToastItem: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let message: String
    let style: AppToastStyle
}
