import SwiftUI

struct AppCard<Content: View>: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.cardInnerGap) {
            content
        }
        .padding(AppLayout.cardPadding(horizontalSizeClass))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppCorners.card, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppCorners.card, style: .continuous)
                .stroke(AppColors.border, lineWidth: 1)
        )
        .shadow(color: AppColors.shadow, radius: 20, x: 0, y: 10)
    }
}
