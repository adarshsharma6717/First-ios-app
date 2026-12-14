import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            PeopleView()
                .tabItem {
                    Label("People", systemImage: "person.2.fill")
                }

            StarshipsView()
                .tabItem {
                    Label("Starships", systemImage: "airplane")
                }

            PlanetsView()
                .tabItem {
                    Label("Planets", systemImage: "globe.europe.africa.fill")
                }
        }
    }
}

#Preview {
    ContentView()
}
