import XCTest
@testable import MyFirstiOsProject

@MainActor
final class PlanetsViewModelTests: XCTestCase {
    func testSuccessfulFetchAndSearch() async {
        let api = MockAPIService()
        api.planetsResponse = APIResponse(count: 1, next: nil, previous: nil, results: [
            Planet(name: "Tatooine", climate: "Arid", terrain: "Desert", population: "200000", url: "1")
        ])
        let viewModel = PlanetsViewModel(api: api)
        viewModel.fetchPlanets()
        await Task.yield()
        await Task.yield()
        XCTAssertEqual(viewModel.planets.first?.name, "Tatooine")
    }
}
