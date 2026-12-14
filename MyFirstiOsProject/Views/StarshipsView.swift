import SwiftUI

struct StarshipsView: View {
    @StateObject private var viewModel = StarshipsViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if let errorMessage = viewModel.errorMessage {
                    ContentUnavailableView {
                        Label("Unable to Load Starships", systemImage: "wifi.slash")
                    } description: {
                        Text(errorMessage)
                    } actions: {
                        Button("Retry") { viewModel.retry() }
                    }
                } else if viewModel.starships.isEmpty && viewModel.isLoading {
                    ProgressView("Loading starships...")
                } else if viewModel.starships.isEmpty {
                    ContentUnavailableView.search
                } else {
                    List {
                        ForEach(viewModel.starships) { starship in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(starship.name)
                                    .font(.headline)
                                Text("Model: \(starship.model)")
                                Text("Manufacturer: \(starship.manufacturer)")
                                Text("Class: \(starship.starshipClass)")
                            }
                            .padding(.vertical, 4)
                            .onAppear {
                                if starship.id == viewModel.starships.last?.id {
                                    viewModel.loadMoreStarships()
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
            .navigationTitle("Starships")
            .searchable(text: $viewModel.searchQuery, prompt: "Search starships")
            .onChange(of: viewModel.searchQuery) { _, newValue in
                viewModel.searchStarships(query: newValue)
            }
            .task {
                viewModel.fetchStarships()
            }
        }
    }
}
