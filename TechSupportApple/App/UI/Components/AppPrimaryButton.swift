import SwiftUI

struct AppPrimaryButton: View {
    private let title: String
    private let isLoading: Bool
    private let isDisabled: Bool
    private let action: () -> Void

    init(
        _ title: String,
        isLoading: Bool = false,
        isDisabled: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.isLoading = isLoading
        self.isDisabled = isDisabled
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                if isLoading {
                    ProgressView()
                        .tint(AppColors.buttonPrimaryText)
                } else {
                    Text(title)
                        .font(AppFonts.button)
                        .foregroundStyle(AppColors.buttonPrimaryText)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: AppSpacing.buttonHeight)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .background(isDisabled || isLoading ? AppColors.accent.opacity(0.65) : AppColors.accent)
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(AppColors.accent.opacity(0.18), lineWidth: 1)
        )
        .disabled(isDisabled || isLoading)
    }
}
