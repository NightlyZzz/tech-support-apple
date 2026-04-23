import Foundation

struct AppTicketCollection: Decodable {
    let data: [AppTicket]
    let meta: AppTicketCollectionMeta
}

struct AppTicketCollectionMeta: Decodable {
    let currentPage: Int
    let lastPage: Int
    let perPage: Int
    let total: Int
}
