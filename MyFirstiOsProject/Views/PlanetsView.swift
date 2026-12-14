import SwiftUI

struct PlanetsView: View {
    @StateObject private var viewModel = PlanetsViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if let errorMessage = viewModel.errorMessage {
                    ContentUnavailableView {
                        Label("Unable to Load Planets", systemImage: "wifi.slash")
                    } description: {
                        Text(errorMessage)
                    } actions: {
                        Button("Retry") { viewModel.retry() }
                    }
                } else if viewModel.planets.isEmpty && viewModel.isLoading {
                    ProgressView("Loading planets...")
                } else if viewModel.planets.isEmpty {
                    ContentUnavailableView.search
                } else {
                    List {
                        ForEach(viewModel.planets) { planet in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(planet.name)
                                    .font(.headline)
                                Text("Climate: \(planet.climate)")
                                Text("Terrain: \(planet.terrain)")
                                Text("Population: \(planet.population)")
                            }
                            .padding(.vertical, 4)
                            .onAppear {
                                if planet.id == viewModel.planets.last?.id {
                                    viewModel.loadMorePlanets()
                                }
                            }
                        }

                        if viewModel.isLoading {
                            HStack {
                                Spacer()
                                ProgressView()
                                Spacer()
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Planets")
            .searchable(text: $viewModel.searchQuery, prompt: "Search planets")
            .onChange(of: viewModel.searchQuery) { _, newValue in
                viewModel.searchPlanets(query: newValue)
            }
            .task {
                viewModel.fetchPlanets()
            }
        }
    }
}
