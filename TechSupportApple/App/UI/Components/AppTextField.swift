#if os(iOS)
import UIKit
#endif
import SwiftUI

struct AppTextField: View {
    private let title: String
    @Binding private var text: String

    #if os(iOS)
    private let keyboardType: UIKeyboardType
    #endif

    #if os(iOS)
    init(
        _ title: String,
        text: Binding<String>,
        keyboardType: UIKeyboardType = .default
    ) {
        self.title = title
        self._text = text
        self.keyboardType = keyboardType
    }
    #else
    init(
        _ title: String,
        text: Binding<String>
    ) {
        self.title = title
        self._text = text
    }
    #endif

    var body: some View {
        Group {
            #if os(iOS)
            TextField(title, text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(keyboardType)
            #else
            TextField(title, text: $text)
                .autocorrectionDisabled()
            #endif
        }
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
