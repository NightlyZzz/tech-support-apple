import Foundation
import Combine

@MainActor
final class UsersViewModel: ObservableObject {
    @Published private(set) var users: [AppUser] = []
    @Published private(set) var isLoading = false
    @Published private(set) var currentPage = 1
    @Published private(set) var lastPage = 1
    @Published private(set) var totalUsers = 0
    @Published var searchQuery = ""
    @Published var errorMessage: String?

    private let userDirectoryService: UserDirectoryService
    private let realtimeSubscriptionController: AppRealtimeSubscriptionController

    private var hasLoadedUsers = false
    private var latestAccessToken: String?
    private var appliedSearchQuery: String?
    private var searchDebounceTask: Task<Void, Never>?
    private var realtimeReloadTask: Task<Void, Never>?
    private var activeRequestIdentifier = UUID()

    init(
        userDirectoryService: UserDirectoryService? = nil,
        realtimeService: AppRealtimeService? = nil
    ) {
        let serviceContainer = AppServiceContainer.shared
        let resolvedRealtimeService = realtimeService ?? serviceContainer.makeRealtimeService()

        self.userDirectoryService = userDirectoryService ?? serviceContainer.userDirectoryService
        self.realtimeSubscriptionController = AppRealtimeSubscriptionController(
            realtimeService: resolvedRealtimeService
        )
    }

    var canGoToPreviousPage: Bool {
        currentPage > 1
    }

    var canGoToNextPage: Bool {
        currentPage < lastPage
    }

    var hasActiveSearch: Bool {
        normalizedSearchQuery != nil
    }

    var directorySubtitle: String {
        let normalizedSearchQuery = normalizedSearchQuery

        guard let normalizedSearchQuery, !normalizedSearchQuery.isEmpty else {
            return "Актуальный список пользователей из системы"
        }

        return "Результаты поиска по запросу «\(normalizedSearchQuery)»"
    }

    func loadUsersIfNeeded(accessToken: String?) async {
        latestAccessToken = accessToken
        await connectRealtimeIfNeeded(accessToken: accessToken)

        if hasLoadedUsers {
            await refreshUsers(accessToken: accessToken)
            return
        }

        await loadUsers(
            accessToken: accessToken,
            page: currentPage,
            searchQuery: normalizedSearchQuery
        )
    }

    func refreshUsers(accessToken: String?) async {
        latestAccessToken = accessToken
        await loadUsers(
            accessToken: accessToken,
            page: currentPage,
            searchQuery: normalizedSearchQuery
        )
    }

    func goToPreviousPage(accessToken: String?) async {
        guard canGoToPreviousPage else {
            return
        }

        currentPage -= 1
        await refreshUsers(accessToken: accessToken)
    }

    func goToNextPage(accessToken: String?) async {
        guard canGoToNextPage else {
            return
        }

        currentPage += 1
        await refreshUsers(accessToken: accessToken)
    }

    func scheduleSearch(accessToken: String?) {
        latestAccessToken = accessToken
        searchDebounceTask?.cancel()

        let nextSearchQuery = normalizedSearchQuery

        searchDebounceTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 300_000_000)

            guard !Task.isCancelled else {
                return
            }

            await self?.performScheduledSearch(nextSearchQuery)
        }
    }

    func clearSearch(accessToken: String?) async {
        latestAccessToken = accessToken
        searchDebounceTask?.cancel()

        let hadSearch = normalizedSearchQuery != nil || appliedSearchQuery != nil

        searchQuery = ""

        guard hadSearch else {
            return
        }

        currentPage = 1

        await loadUsers(
            accessToken: latestAccessToken,
            page: currentPage,
            searchQuery: nil
        )
    }

    func disconnectRealtime() {
        searchDebounceTask?.cancel()
        realtimeReloadTask?.cancel()
        realtimeSubscriptionController.disconnect()
    }

    private var normalizedSearchQuery: String? {
        let trimmedSearchQuery = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmedSearchQuery.isEmpty ? nil : trimmedSearchQuery
    }

    private func performScheduledSearch(_ nextSearchQuery: String?) async {
        guard hasLoadedUsers else {
            return
        }

        if nextSearchQuery == appliedSearchQuery {
            return
        }

        currentPage = 1

        await loadUsers(
            accessToken: latestAccessToken,
            page: currentPage,
            searchQuery: nextSearchQuery
        )
    }

    private func connectRealtimeIfNeeded(accessToken: String?) async {
        do {
            try await realtimeSubscriptionController.connectIfNeeded(
                accessToken: accessToken,
                channelName: "users.all"
            ) { [weak self] eventName, _ in
                self?.handleRealtimeEvent(eventName: eventName)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func handleRealtimeEvent(eventName: String) {
        guard eventName == "user.updated" || eventName == "user.deleted" else {
            return
        }

        realtimeReloadTask?.cancel()

        realtimeReloadTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 200_000_000)

            guard !Task.isCancelled else {
                return
            }

            await self?.refreshUsers(accessToken: self?.latestAccessToken)
        }
    }

    private func loadUsers(
        accessToken: String?,
        page: Int,
        searchQuery: String?
    ) async {
        guard let accessToken, !accessToken.isEmpty else {
            users = []
            applyPaginationMeta(nil)
            errorMessage = "Отсутствует токен доступа"
            return
        }

        let requestIdentifier = UUID()
        activeRequestIdentifier = requestIdentifier

        isLoading = true
        errorMessage = nil

        defer {
            if activeRequestIdentifier == requestIdentifier {
                isLoading = false
            }
        }

        do {
            let loadedCollection = try await userDirectoryService.fetchUsers(
                accessToken: accessToken,
                page: max(page, 1),
                searchQuery: searchQuery
            )

            guard activeRequestIdentifier == requestIdentifier else {
                return
            }

            users = loadedCollection.data
            applyPaginationMeta(loadedCollection.meta)
            appliedSearchQuery = searchQuery
            hasLoadedUsers = true
        } catch {
            guard activeRequestIdentifier == requestIdentifier else {
                return
            }

            users = []
            applyPaginationMeta(nil)
            errorMessage = error.localizedDescription
        }
    }

    private func applyPaginationMeta(_ meta: AppUserCollectionMeta?) {
        currentPage = meta?.currentPage ?? 1
        lastPage = max(meta?.lastPage ?? 1, 1)
        totalUsers = meta?.total ?? users.count
    }
}
