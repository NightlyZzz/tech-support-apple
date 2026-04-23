import SwiftUI

struct TicketDetailRow: View {
    let icon: String
    let title: String
    let value: String
    let usesPanel: Bool

    init(
        icon: String = "circle",
        title: String,
        value: String,
        usesPanel: Bool = false
    ) {
        self.icon = icon
        self.title = title
        self.value = value
        self.usesPanel = usesPanel
    }

    var body: some View {
        Group {
            if usesPanel {
                HStack(alignment: .center, spacing: AppSpacing.medium) {
                    Image(systemName: icon)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(AppColors.secondaryText)
                        .frame(width: 18)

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
            } else {
                VStack(alignment: .leading, spacing: AppSpacing.extraSmall) {
                    Text(title)
                        .font(AppFonts.fieldLabel)
                        .foregroundStyle(AppColors.secondaryText)

                    Text(value)
                        .font(AppFonts.body)
                        .foregroundStyle(AppColors.primaryText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.vertical, AppSpacing.extraSmall)
            }
        }
    }
}
