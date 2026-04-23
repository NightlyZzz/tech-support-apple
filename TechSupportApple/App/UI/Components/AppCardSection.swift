import SwiftUI

struct AppCardSection<Content: View>: View {
    private let title: String
    private let subtitle: String?
    private let systemImage: String?
    private let content: Content

    init(
        _ title: String,
        subtitle: String? = nil,
        systemImage: String? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.content = content()
    }

    var body: some View {
        AppCard {
            if let systemImage, !systemImage.isEmpty {
                AppCardHeader(
                    title,
                    subtitle: subtitle,
                    systemImage: systemImage
                )
            } else {
                AppSectionHeader(
                    title,
                    subtitle: subtitle
                )
            }

            content
        }
    }
}
