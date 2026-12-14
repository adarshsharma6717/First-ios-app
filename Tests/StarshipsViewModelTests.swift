import XCTest
@testable import MyFirstiOsProject

@MainActor
final class StarshipsViewModelTests: XCTestCase {
    func testSuccessfulFetchAndSearch() async {
        let api = MockAPIService()
        api.starshipsResponse = APIResponse(count: 1, next: nil, previous: nil, results: [
            Starship(name: "Falcon", model: "YT-1300", manufacturer: "Corellian", starshipClass: "Light freighter", url: "1")
        ])
        let viewModel = StarshipsViewModel(api: api)
        viewModel.fetchStarships()
        await Task.yield()
        await Task.yield()
        XCTAssertEqual(viewModel.starships.first?.name, "Falcon")
    }
}
