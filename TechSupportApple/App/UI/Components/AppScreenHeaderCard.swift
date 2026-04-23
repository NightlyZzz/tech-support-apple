import SwiftUI

struct AppScreenHeaderCard<Badges: View>: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private let title: String
    private let subtitle: String
    private let systemImage: String
    private let badges: Badges

    init(
        title: String,
        subtitle: String,
        systemImage: String,
        @ViewBuilder badges: () -> Badges
    ) {
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.badges = badges()
    }

    var body: some View {
        AppCard {
            if AppLayout.isCompact(horizontalSizeClass) {
                VStack(alignment: .leading, spacing: AppSpacing.medium) {
                    AppSectionIcon(systemImage: systemImage)

                    VStack(alignment: .leading, spacing: AppSpacing.small) {
                        Text(title)
                            .font(AppFonts.screenTitle)
                            .foregroundStyle(AppColors.primaryText)

                        Text(subtitle)
                            .font(AppFonts.screenSubtitle)
                            .foregroundStyle(AppColors.secondaryText)

                        badges
                    }
                }
            } else {
                HStack(alignment: .top, spacing: AppSpacing.large) {
                    AppSectionIcon(systemImage: systemImage)

                    VStack(alignment: .leading, spacing: AppSpacing.small) {
                        Text(title)
                            .font(AppFonts.screenTitle)
                            .foregroundStyle(AppColors.primaryText)

                        Text(subtitle)
                            .font(AppFonts.screenSubtitle)
                            .foregroundStyle(AppColors.secondaryText)

                        badges
                    }

                    Spacer()
                }
            }
        }
    }
}
