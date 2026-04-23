import SwiftUI

enum AppToastStyle {
    case success
    case error
    case info

    var titleColor: Color {
        switch self {
        case .success:
            return AppColors.success
        case .error:
            return AppColors.destructive
        case .info:
            return AppColors.accent
        }
    }

    var backgroundColor: Color {
        switch self {
        case .success:
            return AppColors.successSoft
        case .error:
            return AppColors.destructiveSoft
        case .info:
            return AppColors.accentSoft
        }
    }

    var systemImage: String {
        switch self {
        case .success:
            return "checkmark.circle.fill"
        case .error:
            return "xmark.octagon.fill"
        case .info:
            return "info.circle.fill"
        }
    }
}
