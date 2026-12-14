import Foundation

enum APIError: LocalizedError, Equatable {
    case invalidURL
    case invalidResponse
    case decodingFailed
    case requestFailed(statusCode: Int)
    case networkUnavailable

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request address was invalid."
        case .invalidResponse:
            return "The server returned an invalid response."
        case .decodingFailed:
            return "Could not read the data returned by the server."
        case .requestFailed(let statusCode):
            return "The server returned an error (\(statusCode))."
        case .networkUnavailable:
            return "Please check your internet connection and try again."
        }
    }
}

protocol APIServiceProtocol {
    func fetchPeople(url: URL?) async throws -> APIResponse<Person>
    func fetchStarships(url: URL?) async throws -> APIResponse<Starship>
    func fetchPlanets(url: URL?) async throws -> APIResponse<Planet>
    func searchPeople(query: String) async throws -> APIResponse<Person>
    func searchStarships(query: String) async throws -> APIResponse<Starship>
    func searchPlanets(query: String) async throws -> APIResponse<Planet>
}

final class APIService: APIServiceProtocol {
    private let session: URLSession
    private let baseURL = URL(string: "https://swapi.py4e.com/api/")
    private let decoder: JSONDecoder

    nonisolated init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .useDefaultKeys
    }

    func fetchPeople(url: URL? = nil) async throws -> APIResponse<Person> {
        try await fetch(url: url ?? peopleURL())
    }

    func fetchStarships(url: URL? = nil) async throws -> APIResponse<Starship> {
        try await fetch(url: url ?? starshipsURL())
    }

    func fetchPlanets(url: URL? = nil) async throws -> APIResponse<Planet> {
        try await fetch(url: url ?? planetsURL())
    }

    func searchPeople(query: String) async throws -> APIResponse<Person> {
        try await fetch(url: peopleURL(search: query))
    }

    func searchStarships(query: String) async throws -> APIResponse<Starship> {
        try await fetch(url: starshipsURL(search: query))
    }

    func searchPlanets(query: String) async throws -> APIResponse<Planet> {
        try await fetch(url: planetsURL(search: query))
    }

    private func peopleURL(search: String? = nil) -> URL? {
        makeURL(path: "people/", search: search)
    }

    private func starshipsURL(search: String? = nil) -> URL? {
        makeURL(path: "starships/", search: search)
    }

    private func planetsURL(search: String? = nil) -> URL? {
        makeURL(path: "planets/", search: search)
    }

    private func makeURL(path: String, search: String? = nil) -> URL? {
        guard let baseURL,
              var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false)
        else {
            return nil
        }

        if let search, !search.isEmpty {
            components.queryItems = [URLQueryItem(name: "search", value: search)]
        }
        return components.url
    }

    private func fetch<T: Decodable>(url: URL?) async throws -> APIResponse<T> {
        guard let url else { throw APIError.invalidURL }

        do {
            let (data, response) = try await session.data(from: url)
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            guard (200...299).contains(httpResponse.statusCode) else {
                throw APIError.requestFailed(statusCode: httpResponse.statusCode)
            }

            do {
                return try decoder.decode(APIResponse<T>.self, from: data)
            } catch {
                throw APIError.decodingFailed
            }
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkUnavailable
        }
    }
}
