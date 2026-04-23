import SwiftUI

struct TicketMetricCard: View {
    let title: String
    let value: String
    let systemImage: String

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.small) {
            AppSectionIcon(
                systemImage: systemImage,
                size: 40,
                iconSize: 18
            )

            Text(title)
                .font(AppFonts.captionSemibold)
                .foregroundStyle(AppColors.secondaryText)

            Text(value)
                .font(AppFonts.metricValue)
                .foregroundStyle(AppColors.primaryText)
        }
        .padding(AppSpacing.medium)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.elevatedCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous)
                .stroke(AppColors.border, lineWidth: 1)
        )
    }
}
