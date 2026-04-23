import SwiftUI

struct AppLoadingView: View {
    private let title: String

    init(_ title: String = "Загрузка...") {
        self.title = title
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    AppColors.screenBackgroundTop,
                    AppColors.screenBackgroundBottom
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: AppSpacing.medium) {
                ProgressView()
                    .controlSize(.large)

                Text(title)
                    .font(AppFonts.body)
                    .foregroundStyle(AppColors.secondaryText)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
