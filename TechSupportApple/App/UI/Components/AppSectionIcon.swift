import SwiftUI

struct AppSectionIcon: View {
    private let systemImage: String
    private let size: CGFloat
    private let cornerRadius: CGFloat
    private let iconSize: CGFloat
    private let foregroundColor: Color
    private let backgroundColor: Color

    init(
        systemImage: String,
        size: CGFloat = 56,
        cornerRadius: CGFloat = AppCorners.field,
        iconSize: CGFloat = 22,
        foregroundColor: Color = AppColors.accent,
        backgroundColor: Color = AppColors.accentSoft
    ) {
        self.systemImage = systemImage
        self.size = size
        self.cornerRadius = cornerRadius
        self.iconSize = iconSize
        self.foregroundColor = foregroundColor
        self.backgroundColor = backgroundColor
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(backgroundColor)

            Image(systemName: systemImage)
                .font(.system(size: iconSize, weight: .semibold))
                .foregroundStyle(foregroundColor)
        }
        .frame(width: size, height: size)
    }
}
