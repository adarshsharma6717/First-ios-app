import Foundation

struct Starship: Codable, Identifiable, Equatable {
    let name: String
    let model: String
    let manufacturer: String
    let starshipClass: String
    let url: String

    var id: String { url }

    enum CodingKeys: String, CodingKey {
        case name
        case model
        case manufacturer
        case url
        case starshipClass = "starship_class"
    }
}
