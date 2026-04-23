import SwiftUI

struct AppFormField<Content: View>: View {
    private let title: String
    private let content: Content

    init(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.extraSmall) {
            Text(title)
                .font(AppFonts.fieldLabel)
                .foregroundStyle(AppColors.secondaryText)

            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
