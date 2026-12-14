import Foundation

final class MockAPIService: APIServiceProtocol {
    var peopleResponse = APIResponse<Person>(count: 0, next: nil, previous: nil, results: [])
    var starshipsResponse = APIResponse<Starship>(count: 0, next: nil, previous: nil, results: [])
    var planetsResponse = APIResponse<Planet>(count: 0, next: nil, previous: nil, results: [])
    var error: Error?

    func fetchPeople(url: URL?) async throws -> APIResponse<Person> {
        if let error { throw error }
        return peopleResponse
    }

    func fetchStarships(url: URL?) async throws -> APIResponse<Starship> {
        if let error { throw error }
        return starshipsResponse
    }

    func fetchPlanets(url: URL?) async throws -> APIResponse<Planet> {
        if let error { throw error }
        return planetsResponse
    }

    func searchPeople(query: String) async throws -> APIResponse<Person> {
        if let error { throw error }
        return peopleResponse
    }

    func searchStarships(query: String) async throws -> APIResponse<Starship> {
        if let error { throw error }
        return starshipsResponse
    }

    func searchPlanets(query: String) async throws -> APIResponse<Planet> {
        if let error { throw error }
        return planetsResponse
    }
}
