import Foundation

enum APIError: Error {
    case invalidURL
    case invalidResponse
}

protocol BooruAPI {
    func search(tags: [String], page: Int) async throws -> [BooruPost]
}

final class BooruAPIClient {
    static let shared = BooruAPIClient()
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func data(from url: URL) async throws -> Data {
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw APIError.invalidResponse
        }
        return data
    }

    func jsonObject(from url: URL) async throws -> Any {
        let data = try await data(from: url)
        return try JSONSerialization.jsonObject(with: data)
    }
}

final class GelbooruAPI: BooruAPI {
    private let credentials: BooruCredentials

    init(credentials: BooruCredentials = .init()) {
        self.credentials = credentials
    }

    func search(tags: [String], page: Int) async throws -> [BooruPost] {
        var components = URLComponents(string: "https://gelbooru.com/index.php")!
        components.queryItems = [
            URLQueryItem(name: "page", value: "dapi"),
            URLQueryItem(name: "s", value: "post"),
            URLQueryItem(name: "q", value: "index"),
            URLQueryItem(name: "json", value: "1"),
            URLQueryItem(name: "limit", value: "50"),
            URLQueryItem(name: "pid", value: "\(page)")
        ] + (tags.isEmpty ? [] : [URLQueryItem(name: "tags", value: tags.joined(separator: "+"))])
        if let key = credentials.apiKey, let user = credentials.userID {
            components.queryItems? += [
                URLQueryItem(name: "api_key", value: key),
                URLQueryItem(name: "user_id", value: user)
            ]
        }
        guard let url = components.url else { throw APIError.invalidURL }
        let object = try await BooruAPIClient.shared.jsonObject(from: url)

        let postsObject: Any
        if let dict = object as? [String: Any], let posts = dict["post"] {
            postsObject = posts
        } else {
            postsObject = object
        }
        let array = postsObject as? [[String: Any]] ?? []
        return array.compactMap { post in
            Self.makePost(post)
        }
    }

    private static func makePost(_ post: [String: Any]) -> BooruPost? {
        let id = "\(post["id"] ?? "")"
        let preview = (post["preview_url"] as? String).flatMap(URL.init(string:))
        let file = (post["file_url"] as? String).flatMap(URL.init(string:))
        let source = (post["source"] as? String).flatMap(URL.init(string:))
        let tags = (post["tags"] as? String)?.split(separator: " ").map(String.init) ?? []
        return BooruPost(id: id, previewURL: preview, fileURL: file,
                         width: post["width"] as? Int, height: post["height"] as? Int,
                         tags: tags, rating: post["rating"] as? String,
                         source: source, booru: .gelbooru)
    }
}

final class DanbooruAPI: BooruAPI {
    private let credentials: BooruCredentials
    init(credentials: BooruCredentials) { self.credentials = credentials }

    func search(tags: [String], page: Int) async throws -> [BooruPost] {
        var components = URLComponents(string: "https://danbooru.donmai.us/posts.json")!
        components.queryItems = [
            URLQueryItem(name: "tags", value: tags.joined(separator: " ")),
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "limit", value: "50")
        ]
        if let login = credentials.login, let key = credentials.apiKey {
            components.queryItems? += [
                URLQueryItem(name: "login", value: login),
                URLQueryItem(name: "api_key", value: key)
            ]
        }
        guard let url = components.url else { throw APIError.invalidURL }
        let array = try await BooruAPIClient.shared.jsonObject(from: url) as? [[String: Any]] ?? []
        return array.compactMap(Self.makePost)
    }

    private static func makePost(_ post: [String: Any]) -> BooruPost? {
        guard let id = post["id"] else { return nil }
        let preview = (post["preview_file_url"] as? String).flatMap(URL.init(string:))
        let file = ((post["file_url"] as? String) ?? (post["large_file_url"] as? String)).flatMap(URL.init(string:))
        let source = (post["source"] as? String).flatMap(URL.init(string:))
        let tagString = post["tag_string"] as? String ?? ""
        return BooruPost(id: "\(id)", previewURL: preview, fileURL: file,
                         width: post["image_width"] as? Int, height: post["image_height"] as? Int,
                         tags: tagString.split(separator: " ").map(String.init),
                         rating: post["rating"] as? String, source: source, booru: .danbooru)
    }
}

final class Rule34API: BooruAPI {
    private let credentials: BooruCredentials
    init(credentials: BooruCredentials) { self.credentials = credentials }

    func search(tags: [String], page: Int) async throws -> [BooruPost] {
        try await GoldAPI.search(
            baseURL: "https://api.rule34.xxx/index.php",
            booru: .rule34,
            tags: tags,
            page: page,
            credentials: credentials
        )
    }
}

final class XbooruAPI: BooruAPI {
    private let credentials: BooruCredentials
    init(credentials: BooruCredentials) { self.credentials = credentials }

    func search(tags: [String], page: Int) async throws -> [BooruPost] {
        try await GoldAPI.search(
            baseURL: "https://xbooru.com/index.php",
            booru: .xbooru,
            tags: tags,
            page: page,
            credentials: credentials
        )
    }
}

enum GoldAPI {
    static func search(baseURL: String, booru: Booru, tags: [String], page: Int,
                       credentials: BooruCredentials) async throws -> [BooruPost] {
        var components = URLComponents(string: baseURL)!
        components.queryItems = [
            URLQueryItem(name: "page", value: "dapi"),
            URLQueryItem(name: "s", value: "post"),
            URLQueryItem(name: "q", value: "index"),
            URLQueryItem(name: "json", value: "1"),
            URLQueryItem(name: "limit", value: "50"),
            URLQueryItem(name: "pid", value: "\(page)")
        ] + (tags.isEmpty ? [] : [URLQueryItem(name: "tags", value: tags.joined(separator: "+"))])
        if let key = credentials.apiKey, let user = credentials.userID {
            components.queryItems? += [
                URLQueryItem(name: "api_key", value: key),
                URLQueryItem(name: "user_id", value: user)
            ]
        }
        guard let url = components.url else { throw APIError.invalidURL }
        let object = try await BooruAPIClient.shared.jsonObject(from: url)
        let postsObject: Any
        if let dict = object as? [String: Any], let posts = dict["post"] {
            postsObject = posts
        } else {
            postsObject = object
        }
        let array = postsObject as? [[String: Any]] ?? []
        return array.compactMap { post in
            let id = "\(post["id"] ?? "")"
            let preview = ((post["preview_url"] as? String) ?? (post["preview"] as? String)).flatMap(URL.init(string:))
            let file = ((post["file_url"] as? String) ?? (post["image"] as? String)).flatMap(URL.init(string:))
            let source = (post["source"] as? String).flatMap(URL.init(string:))
            let tags = (post["tags"] as? String)?.split(separator: " ").map(String.init) ?? []
            return BooruPost(id: id, previewURL: preview, fileURL: file,
                             width: post["width"] as? Int, height: post["height"] as? Int,
                             tags: tags, rating: post["rating"] as? String,
                             source: source, booru: booru)
        }
    }
}
