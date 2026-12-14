import Foundation

struct Person: Codable, Identifiable, Equatable {
    let name: String
    let gender: String
    let birthYear: String
    let height: String
    let url: String

    var id: String { url }

    enum CodingKeys: String, CodingKey {
        case name
        case gender
        case height
        case url
        case birthYear = "birth_year"
    }
}
