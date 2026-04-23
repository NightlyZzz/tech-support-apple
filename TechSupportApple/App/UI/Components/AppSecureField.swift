import SwiftUI

struct AppSecureField: View {
    private let title: String
    @Binding private var text: String

    init(
        _ title: String,
        text: Binding<String>
    ) {
        self.title = title
        self._text = text
    }

    var body: some View {
        SecureField(title, text: $text)
            .font(AppFonts.body)
            .padding(.horizontal, AppSpacing.medium)
            .frame(height: AppSpacing.fieldHeight)
            .background(AppColors.fieldBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous)
                    .stroke(AppColors.border, lineWidth: 1)
            )
    }
}
