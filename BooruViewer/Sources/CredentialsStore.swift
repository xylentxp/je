import Foundation

enum CredentialsStore {
    // Local/private development values are loaded from app target build settings.
    // Never add real values to tracked source or Info.plist.
    static let gelbooru = BooruCredentials(
        apiKey: Bundle.main.object(forInfoDictionaryKey: "GELBOORU_API_KEY") as? String,
        userID: Bundle.main.object(forInfoDictionaryKey: "GELBOORU_USER_ID") as? String,
        login: nil
    )
    static let danbooru = BooruCredentials(
        apiKey: Bundle.main.object(forInfoDictionaryKey: "DANBOORU_API_KEY") as? String,
        userID: nil,
        login: Bundle.main.object(forInfoDictionaryKey: "DANBOORU_LOGIN") as? String
    )
    static let rule34 = BooruCredentials(
        apiKey: Bundle.main.object(forInfoDictionaryKey: "RULE34_API_KEY") as? String,
        userID: Bundle.main.object(forInfoDictionaryKey: "RULE34_USER_ID") as? String,
        login: nil
    )
    static let xbooru = BooruCredentials(
        apiKey: Bundle.main.object(forInfoDictionaryKey: "XBOORU_API_KEY") as? String,
        userID: Bundle.main.object(forInfoDictionaryKey: "XBOORU_USER_ID") as? String,
        login: nil
    )
}
