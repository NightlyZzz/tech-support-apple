import Foundation

struct AppUserCollection: Decodable {
    let data: [AppUser]
    let meta: AppUserCollectionMeta
}

struct AppUserCollectionMeta: Decodable {
    let currentPage: Int
    let lastPage: Int
    let perPage: Int
    let total: Int
}
