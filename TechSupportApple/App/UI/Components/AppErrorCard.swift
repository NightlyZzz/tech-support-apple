import SwiftUI

struct AppErrorCard: View {
    private let message: String

    init(_ message: String) {
        self.message = message
    }

    var body: some View {
        AppCard {
            AppSectionHeader("Ошибка")

            Text(message)
                .font(AppFonts.body)
                .foregroundStyle(AppColors.destructive)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
