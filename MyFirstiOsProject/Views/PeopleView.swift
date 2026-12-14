import SwiftUI

struct PeopleView: View {
    @StateObject private var viewModel = PeopleViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if let errorMessage = viewModel.errorMessage {
                    ContentUnavailableView {
                        Label("Unable to Load People", systemImage: "wifi.slash")
                    } description: {
                        Text(errorMessage)
                    } actions: {
                        Button("Retry") { viewModel.retry() }
                    }
                } else if viewModel.people.isEmpty && viewModel.isLoading {
                    ProgressView("Loading people...")
                } else if viewModel.people.isEmpty {
                    ContentUnavailableView.search
                } else {
                    List {
                        ForEach(viewModel.people) { person in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(person.name)
                                    .font(.headline)
                                Text("Gender: \(person.gender)")
                                Text("Birth Year: \(person.birthYear)")
                                Text("Height: \(person.height) cm")
                            }
                            .padding(.vertical, 4)
                            .onAppear {
                                if person.id == viewModel.people.last?.id {
                                    viewModel.loadMorePeople()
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
            .navigationTitle("People")
            .searchable(text: $viewModel.searchQuery, prompt: "Search characters")
            .onChange(of: viewModel.searchQuery) { _, newValue in
                viewModel.searchPeople(query: newValue)
            }
            .task {
                viewModel.fetchPeople()
            }
        }
    }
}
