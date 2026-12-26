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

## GitHub Actions unsigned build

The `unsigned-ios.yml` workflow archives the app on a macOS runner and uploads an unsigned `.ipa` artifact.

Optionally add these repository Actions secrets so the CI build receives credentials:

- `GELBOORU_API_KEY`
- `GELBOORU_USER_ID`
- `DANBOORU_API_KEY`
- `DANBOORU_LOGIN`
- `RULE34_API_KEY`
- `RULE34_USER_ID`
- `XBOORU_API_KEY`
- `XBOORU_USER_ID`

After pushing to `main`, or running the workflow manually, download `BooruViewer_unsigned` from the workflow run’s artifacts. The IPA is intentionally unsigned. Sign it on macOS with your certificate/profile before sideloading, for example by assigning signing after extraction or by opening/importing the archive in Xcode.

Credential files and GitHub Actions secrets must not be committed. The workflow creates `Local.private.xcconfig` during the runner build only.
