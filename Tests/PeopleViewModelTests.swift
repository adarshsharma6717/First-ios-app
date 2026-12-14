import XCTest
@testable import MyFirstiOsProject

@MainActor
final class PeopleViewModelTests: XCTestCase {
    func testSuccessfulFetch() async {
        let api = MockAPIService()
        api.peopleResponse = APIResponse(count: 1, next: nil, previous: nil, results: [
            Person(name: "Luke", gender: "male", birthYear: "19BBY", height: "172", url: "1")
        ])
        let viewModel = PeopleViewModel(api: api)
        viewModel.fetchPeople()
        await Task.yield()
        await Task.yield()
        XCTAssertEqual(viewModel.people.first?.name, "Luke")
        XCTAssertFalse(viewModel.isLoading)
    }

    func testErrorState() async {
        let api = MockAPIService()
        api.error = APIError.networkUnavailable
        let viewModel = PeopleViewModel(api: api)
        viewModel.fetchPeople()
        await Task.yield()
        await Task.yield()
        XCTAssertEqual(viewModel.errorMessage, APIError.networkUnavailable.localizedDescription)
    }
}
