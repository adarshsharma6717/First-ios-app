import Foundation

struct Planet: Codable, Identifiable, Equatable {
    let name: String
    let climate: String
    let terrain: String
    let population: String
    let url: String

    var id: String { url }
}
