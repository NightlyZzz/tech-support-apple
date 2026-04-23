import SwiftUI

struct AppPaginationControl: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    let currentPage: Int
    let totalPages: Int
    let onPrevious: () -> Void
    let onNext: () -> Void

    var body: some View {
        if totalPages > 1 {
            if AppLayout.isCompact(horizontalSizeClass) {
                VStack(spacing: AppSpacing.medium) {
                    Text("Страница \(currentPage) из \(totalPages)")
                        .font(AppFonts.body)
                        .foregroundStyle(AppColors.secondaryText)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)

                    HStack(spacing: AppSpacing.medium) {
                        previousButton
                        nextButton
                    }
                }
            } else {
                HStack(spacing: AppSpacing.medium) {
                    previousButton

                    Spacer()

                    Text("Страница \(currentPage) из \(totalPages)")
                        .font(AppFonts.body)
                        .foregroundStyle(AppColors.secondaryText)
                        .multilineTextAlignment(.center)

                    Spacer()

                    nextButton
                }
            }
        }
    }

    private var previousButton: some View {
        Button(action: onPrevious) {
            HStack(spacing: AppSpacing.extraSmall) {
                Image(systemName: "chevron.left")
                Text("Назад")
            }
            .font(AppFonts.bodySemibold)
            .foregroundStyle(previousTextColor)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, AppSpacing.medium)
            .frame(height: AppSpacing.fieldHeight)
            .background(previousBackgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous)
                    .stroke(AppColors.border, lineWidth: 1)
            )
            .opacity(currentPage <= 1 ? 0.7 : 1)
        }
        .buttonStyle(.plain)
        .disabled(currentPage <= 1)
    }

    private var nextButton: some View {
        Button(action: onNext) {
            HStack(spacing: AppSpacing.extraSmall) {
                Text("Далее")
                Image(systemName: "chevron.right")
            }
            .font(AppFonts.bodySemibold)
            .foregroundStyle(nextTextColor)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, AppSpacing.medium)
            .frame(height: AppSpacing.fieldHeight)
            .background(nextBackgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous)
                    .stroke(AppColors.border, lineWidth: 1)
            )
            .opacity(currentPage >= totalPages ? 0.7 : 1)
        }
        .buttonStyle(.plain)
        .disabled(currentPage >= totalPages)
    }

    private var previousTextColor: Color {
        currentPage <= 1 ? AppColors.tertiaryText : AppColors.primaryText
    }

    private var previousBackgroundColor: Color {
        currentPage <= 1 ? AppColors.fieldBackground : AppColors.elevatedCardBackground
    }

    private var nextTextColor: Color {
        currentPage >= totalPages ? AppColors.tertiaryText : AppColors.primaryText
    }

    private var nextBackgroundColor: Color {
        currentPage >= totalPages ? AppColors.fieldBackground : AppColors.elevatedCardBackground
    }
}
