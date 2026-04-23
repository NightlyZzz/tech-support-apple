import SwiftUI

struct AppCardHeader: View {
    private let title: String
    private let subtitle: String?
    private let systemImage: String
    private let foregroundColor: Color
    private let backgroundColor: Color

    init(
        _ title: String,
        subtitle: String? = nil,
        systemImage: String,
        foregroundColor: Color = AppColors.accent,
        backgroundColor: Color = AppColors.accentSoft
    ) {
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.foregroundColor = foregroundColor
        self.backgroundColor = backgroundColor
    }

    var body: some View {
        HStack(alignment: .top, spacing: AppSpacing.medium) {
            AppSectionIcon(
                systemImage: systemImage,
                foregroundColor: foregroundColor,
                backgroundColor: backgroundColor
            )

            VStack(alignment: .leading, spacing: AppSpacing.extraSmall) {
                Text(title)
                    .font(AppFonts.sectionTitle)
                    .foregroundStyle(AppColors.primaryText)

                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(AppFonts.body)
                        .foregroundStyle(AppColors.tertiaryText)
                }
            }

            Spacer()
        }
    }
}
