import SwiftUI

struct TicketsListScreen<ListContent: View, EmptyContent: View>: View {
    let isLoading: Bool
    let isEmpty: Bool
    let errorMessage: String?
    let loadingTitle: String
    let listTitle: String
    let listSubtitle: String
    @ViewBuilder let listContent: () -> ListContent
    @ViewBuilder let emptyContent: () -> EmptyContent

    var body: some View {
        if isLoading && isEmpty {
            AppCard {
                AppLoadingView(loadingTitle)
                    .frame(maxWidth: .infinity, minHeight: 160)
            }
        } else if isEmpty, let errorMessage, !errorMessage.isEmpty {
            TicketEmptyStateCard(
                title: "Не удалось загрузить данные",
                subtitle: "Список сейчас недоступен",
                message: errorMessage
            )
        } else if isEmpty {
            emptyContent()
        } else {
            AppCardSection(
                listTitle,
                subtitle: listSubtitle
            ) {
                listContent()
            }
        }
    }
}
