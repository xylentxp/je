# Booru Viewer

This folder contains a macOS/Xcode-ready SwiftUI scaffold. It needs to be opened and built in Xcode on macOS.

## Local private credentials

Create an ignored `Local.private.xcconfig` beside this project and add target build settings:

```text
GELBOORU_API_KEY =
GELBOORU_USER_ID =
DANBOORU_API_KEY =
DANBOORU_LOGIN =
RULE34_API_KEY =
RULE34_USER_ID =
XBOORU_API_KEY =
XBOORU_USER_ID =
```

Configure the app target to read these values and expose them to `Info.plist` with keys of the same names. Prefer moving credentials to Keychain before any distribution.

The supplied API secrets should be revoked after private development. Keys and user IDs must not be committed or placed in logs/screenshots.
