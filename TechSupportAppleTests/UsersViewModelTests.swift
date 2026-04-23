import XCTest
@testable import TechSupportApple

@MainActor
final class UsersViewModelTests: XCTestCase {
    func test_initial_load_reads_first_page_and_meta() async {
        let userService = MockUserDirectoryService()
        let realtimeService = MockRealtimeService()

        userService.fetchUsersHandler = { _, page, searchQuery in
            XCTAssertEqual(page, 1)
            XCTAssertNil(searchQuery)

            return makeUserCollection(
                data: [makeUser(id: 1), makeUser(id: 2)],
                currentPage: 1,
                lastPage: 3,
                total: 31
            )
        }

        let viewModel = UsersViewModel(
            userDirectoryService: userService,
            realtimeService: realtimeService
        )

        await viewModel.loadUsersIfNeeded(accessToken: "token")

        XCTAssertEqual(viewModel.users.count, 2)
        XCTAssertEqual(viewModel.currentPage, 1)
        XCTAssertEqual(viewModel.lastPage, 3)
        XCTAssertEqual(viewModel.totalUsers, 31)
        XCTAssertEqual(realtimeService.subscribedChannels, ["users.all"])
    }

    func test_schedule_search_resets_page_and_applies_query() async {
        let userService = MockUserDirectoryService()
        let realtimeService = MockRealtimeService()

        userService.fetchUsersHandler = { _, page, searchQuery in
            makeUserCollection(
                data: [makeUser(id: page)],
                currentPage: page,
                lastPage: 4,
                total: 50
            )
        }

        let viewModel = UsersViewModel(
            userDirectoryService: userService,
            realtimeService: realtimeService
        )

        await viewModel.loadUsersIfNeeded(accessToken: "token")
        await viewModel.goToNextPage(accessToken: "token")

        viewModel.searchQuery = "  Иван  "
        viewModel.scheduleSearch(accessToken: "token")

        try? await Task.sleep(nanoseconds: 450_000_000)

        XCTAssertEqual(viewModel.currentPage, 1)
        XCTAssertEqual(userService.fetchUsersCalls.last?.page, 1)
        XCTAssertEqual(userService.fetchUsersCalls.last?.searchQuery, "Иван")
    }

    func test_clear_search_immediately_resets_page_and_query() async {
        let userService = MockUserDirectoryService()
        let realtimeService = MockRealtimeService()

        userService.fetchUsersHandler = { _, page, searchQuery in
            makeUserCollection(
                data: [makeUser(id: page)],
                currentPage: page,
                lastPage: 2,
                total: 16
            )
        }

        let viewModel = UsersViewModel(
            userDirectoryService: userService,
            realtimeService: realtimeService
        )

        await viewModel.loadUsersIfNeeded(accessToken: "token")
        viewModel.searchQuery = "Иван"
        viewModel.scheduleSearch(accessToken: "token")

        try? await Task.sleep(nanoseconds: 450_000_000)
        await viewModel.clearSearch(accessToken: "token")

        XCTAssertEqual(viewModel.searchQuery, "")
        XCTAssertEqual(viewModel.currentPage, 1)
        XCTAssertEqual(userService.fetchUsersCalls.last?.searchQuery, nil)
    }
}
