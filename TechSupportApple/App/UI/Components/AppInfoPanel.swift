import SwiftUI

struct AppInfoPanel: View {
    private let icon: String
    private let title: String
    private let value: String

    init(
        icon: String,
        title: String,
        value: String
    ) {
        self.icon = icon
        self.title = title
        self.value = value
    }

    var body: some View {
        HStack(alignment: .center, spacing: AppSpacing.medium) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(AppColors.secondaryText)
                .frame(width: 20)

            VStack(alignment: .leading, spacing: AppSpacing.extraSmall) {
                Text(title)
                    .font(AppFonts.caption)
                    .foregroundStyle(AppColors.secondaryText)

                Text(value)
                    .font(AppFonts.bodySemibold)
                    .foregroundStyle(AppColors.primaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(AppSpacing.medium)
        .background(AppColors.ticketMetaBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous))
    }
}
