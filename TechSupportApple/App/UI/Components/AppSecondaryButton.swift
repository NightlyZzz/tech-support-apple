import SwiftUI

struct AppSecondaryButton: View {
    private let title: String
    private let role: ButtonRole?
    private let action: () -> Void

    init(
        _ title: String,
        role: ButtonRole? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.role = role
        self.action = action
    }

    var body: some View {
        Button(role: role, action: action) {
            Text(title)
                .font(AppFonts.button)
                .foregroundStyle(textColor)
                .frame(maxWidth: .infinity)
                .frame(height: AppSpacing.buttonHeight)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .background(backgroundColor)
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(borderColor, lineWidth: 1)
        )
    }

    private var backgroundColor: Color {
        role == .destructive ? AppColors.destructiveSoft : AppColors.fieldBackground
    }

    private var borderColor: Color {
        role == .destructive ? AppColors.destructive.opacity(0.22) : AppColors.border
    }

    private var textColor: Color {
        role == .destructive ? AppColors.destructive : AppColors.primaryText
    }
}
