import SwiftUI

struct TicketEmptyStateCard: View {
    let title: String
    let subtitle: String
    let message: String

    var body: some View {
        AppCard {
            VStack(spacing: AppSpacing.medium) {
                AppSectionIcon(systemImage: "tray")

                VStack(spacing: AppSpacing.extraSmall) {
                    Text(title)
                        .font(AppFonts.sectionTitle)
                        .foregroundStyle(AppColors.primaryText)

                    Text(subtitle)
                        .font(AppFonts.body)
                        .foregroundStyle(AppColors.secondaryText)

                    Text(message)
                        .font(AppFonts.body)
                        .foregroundStyle(AppColors.tertiaryText)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppSpacing.large)
        }
    }
}
