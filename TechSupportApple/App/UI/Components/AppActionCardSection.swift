import SwiftUI

struct AppActionCardSection<HeaderContent: View, ActionsContent: View>: View {
    private let title: String
    private let subtitle: String?
    private let headerContent: HeaderContent
    private let actionsContent: ActionsContent

    init(
        _ title: String,
        subtitle: String? = nil,
        @ViewBuilder headerContent: () -> HeaderContent,
        @ViewBuilder actions: () -> ActionsContent
    ) {
        self.title = title
        self.subtitle = subtitle
        self.headerContent = headerContent()
        self.actionsContent = actions()
    }

    var body: some View {
        AppCard {
            AppSectionHeader(
                title,
                subtitle: subtitle
            )

            headerContent

            VStack(alignment: .leading, spacing: AppSpacing.medium) {
                actionsContent
            }
        }
    }
}
