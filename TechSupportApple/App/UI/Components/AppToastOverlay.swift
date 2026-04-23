import SwiftUI

struct AppToastOverlay: View {
    @StateObject private var toastCenter = AppToastCenter.shared

    var body: some View {
        Group {
            if let toast = toastCenter.currentToast {
                HStack(alignment: .top, spacing: AppSpacing.small) {
                    Image(systemName: toast.style.systemImage)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(toast.style.titleColor)

                    VStack(alignment: .leading, spacing: AppSpacing.extraSmall) {
                        Text(toast.title)
                            .font(AppFonts.bodySemibold)
                            .foregroundStyle(AppColors.primaryText)

                        Text(toast.message)
                            .font(AppFonts.caption)
                            .foregroundStyle(AppColors.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Button {
                        toastCenter.dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(AppColors.tertiaryText)
                            .padding(8)
                    }
                    .buttonStyle(.plain)
                }
                .padding(AppSpacing.medium)
                .frame(maxWidth: 360, alignment: .leading)
                .background(AppColors.elevatedCardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppCorners.card, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: AppCorners.card, style: .continuous)
                        .stroke(toast.style.backgroundColor, lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.18), radius: 16, x: 0, y: 10)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .allowsHitTesting(toastCenter.currentToast != nil)
    }
}
