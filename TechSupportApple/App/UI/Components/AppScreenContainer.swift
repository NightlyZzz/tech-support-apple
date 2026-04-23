import SwiftUI

struct AppScreenContainer<Header: View, Content: View>: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private let title: String
    private let maxContentWidth: CGFloat
    private let header: Header
    private let content: Content

    init(
        _ title: String,
        maxContentWidth: CGFloat = AppSpacing.maxContentWidth,
        @ViewBuilder header: () -> Header,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.maxContentWidth = maxContentWidth
        self.header = header()
        self.content = content()
    }

    var body: some View {
        NavigationStack {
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

                ScrollView {
                    VStack(alignment: .leading, spacing: AppLayout.sectionGap(horizontalSizeClass)) {
                        header
                        content
                    }
                    .frame(maxWidth: maxContentWidth)
                    .padding(.horizontal, AppLayout.contentHorizontalPadding(horizontalSizeClass))
                    .padding(.vertical, AppLayout.contentVerticalPadding(horizontalSizeClass))
                    .frame(maxWidth: .infinity)
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle(title)
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
        }
    }
}
