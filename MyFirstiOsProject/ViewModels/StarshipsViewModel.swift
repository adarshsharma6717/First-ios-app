import Foundation
import Combine

@MainActor
final class StarshipsViewModel: ObservableObject {
    @Published private(set) var starships: [Starship] = []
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

    func fetchStarships() {
        requestGeneration += 1
        let generation = requestGeneration
        starships = []
        nextURL = nil
        searchTask?.cancel()
        Task { await performFetch(generation: generation) }
    }

    func searchStarships(query: String) {
        searchTask?.cancel()
        if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            fetchStarships()
            return
        }
        let generation = requestGeneration + 1
        requestGeneration = generation
        starships = []
        nextURL = nil
        errorMessage = nil
        searchTask = Task { [weak self] in
            guard let self else { return }
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            await self.performSearch(query: query, generation: generation)
        }
    }

    func loadMoreStarships() {
        guard let nextURL, !isLoading else { return }
        let generation = requestGeneration
        Task { await performFetch(url: nextURL, generation: generation) }
    }

    func retry() {
        searchQuery.isEmpty ? fetchStarships() : searchStarships(query: searchQuery)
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
            let response = try await api.fetchStarships(url: url)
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
            let response = try await api.searchStarships(query: query)
            guard generation == requestGeneration else { return }
            starships = response.results
            nextURL = response.next.flatMap(URL.init(string:))
        } catch {
            guard generation == requestGeneration else { return }
            errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

    private func appendUnique(_ items: [Starship]) {
        let existingIDs = Set(starships.map(\.id))
        starships.append(contentsOf: items.filter { !existingIDs.contains($0.id) })
    }
}
