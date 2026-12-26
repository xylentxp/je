import Foundation

enum Booru: String, CaseIterable, Identifiable {
    case gelbooru
    case danbooru
    case rule34
    case xbooru

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .gelbooru: "Gelbooru"
        case .danbooru: "Danbooru"
        case .rule34: "Rule34"
        case .xbooru: "Xbooru"
        }
    }
}

struct BooruPost: Identifiable, Hashable {
    let id: String
    let previewURL: URL?
    let fileURL: URL?
    let width: Int?
    let height: Int?
    let tags: [String]
    let rating: String?
    let source: URL?
    let booru: Booru
}

struct BooruCredentials: Codable {
    var apiKey: String?
    var userID: String?
    var login: String?
}
