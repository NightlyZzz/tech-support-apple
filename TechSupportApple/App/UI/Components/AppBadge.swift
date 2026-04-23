import SwiftUI

struct AppBadge: View {
    private let title: String
    private let systemImage: String?
    private let textColor: Color
    private let backgroundColor: Color
    private let borderColor: Color?

    init(
        _ title: String,
        systemImage: String? = nil,
        textColor: Color = AppColors.primaryText,
        backgroundColor: Color = AppColors.elevatedCardBackground,
        borderColor: Color? = nil
    ) {
        self.title = title
        self.systemImage = systemImage
        self.textColor = textColor
        self.backgroundColor = backgroundColor
        self.borderColor = borderColor
    }

    var body: some View {
        HStack(spacing: AppSpacing.extraSmall) {
            if let systemImage, !systemImage.isEmpty {
                Image(systemName: systemImage)
                    .font(.system(size: 11, weight: .semibold))
            }

            Text(title)
                .font(AppFonts.captionSemibold)
                .lineLimit(1)
        }
        .foregroundStyle(textColor)
        .padding(.horizontal, AppSpacing.badgeHorizontal)
        .padding(.vertical, AppSpacing.badgeVertical)
        .background(backgroundColor)
        .clipShape(Capsule())
        .overlay {
            if let borderColor {
                Capsule()
                    .stroke(borderColor, lineWidth: 1)
            }
        }
    }
}
