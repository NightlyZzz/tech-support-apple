import SwiftUI

struct TicketInfoLine: View {
    let systemImage: String
    let value: String

    var body: some View {
        HStack(spacing: AppSpacing.small) {
            Image(systemName: systemImage)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(AppColors.secondaryText)

            Text(value)
                .font(AppFonts.body)
                .foregroundStyle(AppColors.secondaryText)
                .lineLimit(1)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, AppSpacing.medium)
        .frame(height: AppSpacing.fieldHeight)
        .background(AppColors.ticketMetaBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous))
    }
}
