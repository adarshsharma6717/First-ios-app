import Foundation
import Combine

@MainActor
final class PlanetsViewModel: ObservableObject {
    @Published private(set) var planets: [Planet] = []
    @Published var searchQuery = ""
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let api: APIServiceProtocol
    private var nextURL: URL?
    private var searchTask: Task<Void, Never>?
    private var requestGeneration = 0

    init(api: APIServiceProtocol = APIService()) {
        self.api = api
    }

    func fetchPlanets() {
        requestGeneration += 1
        let generation = requestGeneration
        planets = []
        nextURL = nil
        searchTask?.cancel()
        Task { await performFetch(generation: generation) }
    }

    func searchPlanets(query: String) {
        searchTask?.cancel()
        if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            fetchPlanets()
            return
        }
        let generation = requestGeneration + 1
        requestGeneration = generation
        planets = []
        nextURL = nil
        errorMessage = nil
        searchTask = Task { [weak self] in
            guard let self else { return }
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            await self.performSearch(query: query, generation: generation)
        }
    }

    func loadMorePlanets() {
        guard let nextURL, !isLoading else { return }
        let generation = requestGeneration
        Task { await performFetch(url: nextURL, generation: generation) }
    }

    func retry() {
        searchQuery.isEmpty ? fetchPlanets() : searchPlanets(query: searchQuery)
    }

    private func performFetch(url: URL? = nil, generation: Int) async {
        isLoading = true
        errorMessage = nil
        defer {
            if generation == requestGeneration {
                isLoading = false
            }
        }
        do {
            let response = try await api.fetchPlanets(url: url)
            guard generation == requestGeneration else { return }
            appendUnique(response.results)
            nextURL = response.next.flatMap(URL.init(string:))
        } catch {
            guard generation == requestGeneration else { return }
            errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

    private func performSearch(query: String, generation: Int) async {
        isLoading = true
        errorMessage = nil
        defer {
            if generation == requestGeneration {
                isLoading = false
            }
        }
        do {
            let response = try await api.searchPlanets(query: query)
            guard generation == requestGeneration else { return }
            planets = response.results
            nextURL = response.next.flatMap(URL.init(string:))
        } catch {
            guard generation == requestGeneration else { return }
            errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

    private func appendUnique(_ items: [Planet]) {
        let existingIDs = Set(planets.map(\.id))
        planets.append(contentsOf: items.filter { !existingIDs.contains($0.id) })
    }
}
