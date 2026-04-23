import Foundation
import Combine
import SwiftUI

@MainActor
final class AppToastCenter: ObservableObject {
    static let shared = AppToastCenter()

    @Published private(set) var currentToast: AppToastItem?

    private var dismissTask: Task<Void, Never>?

    private init() {
    }

    func show(
        title: String,
        message: String,
        style: AppToastStyle,
        duration: UInt64 = 2_500_000_000
    ) {
        dismissTask?.cancel()

        withAnimation(.spring(response: 0.3, dampingFraction: 0.9)) {
            currentToast = AppToastItem(
                title: title,
                message: message,
                style: style
            )
        }

        dismissTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: duration)

            guard !Task.isCancelled else {
                return
            }

            await MainActor.run {
                self?.dismiss()
            }
        }
    }

    func dismiss() {
        dismissTask?.cancel()
        dismissTask = nil

        withAnimation(.spring(response: 0.3, dampingFraction: 0.9)) {
            currentToast = nil
        }
    }
}
