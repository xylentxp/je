import SwiftUI

struct ContentView: View {
    @State private var selectedBooru: Booru = .gelbooru
    @State private var query = ""
    @State private var posts: [BooruPost] = []
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            VStack {
                Picker("Source", selection: $selectedBooru) {
                    ForEach(Booru.allCases) { booru in
                        Text(booru.displayName).tag(booru)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                List(posts, id: \.id) { post in
                    VStack(alignment: .leading) {
                        Text(post.id)
                        Text(post.tags.prefix(8).joined(separator: " "))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .overlay {
                    if posts.isEmpty {
                        ContentUnavailableView("Search for posts", systemImage: "photo.on.rectangle")
                    }
                }
            }
            .searchable(text: $query, prompt: "Tags")
            .navigationTitle("Booru Viewer")
            .toolbar {
                Button("Search") { Task { await search() } }
            }
            .alert("Error", isPresented: .constant(errorMessage != nil), presenting: errorMessage) { _ in
                Button("OK") { errorMessage = nil }
            } message: { message in
                Text(message)
            }
        }
    }

    @MainActor
    private func search() async {
        do {
            let tags = query.split(separator: " ").map(String.init)
            switch selectedBooru {
            case .gelbooru:
                posts = try await GelbooruAPI().search(tags: tags, page: 0)
            case .danbooru:
                posts = try await DanbooruAPI(credentials: CredentialsStore.danbooru).search(tags: tags, page: 1)
            case .rule34:
                posts = try await Rule34API(credentials: CredentialsStore.rule34).search(tags: tags, page: 0)
            case .xbooru:
                posts = try await XbooruAPI(credentials: CredentialsStore.xbooru).search(tags: tags, page: 0)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
