import SwiftUI
import UniformTypeIdentifiers
import Security

@main
struct IPAPrimeAdminApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct AppRecord: Codable, Identifiable {
    let id: String
    var name: String
    var category: String
    var version: String
    var icon: String
    var description: String
    var size: String?
    var downloadUrl: String?
}

@MainActor
final class AdminStore: ObservableObject {
    @Published var apps: [AppRecord] = []
    @Published var status = "Connect to your IPA PRIME store"
    @Published var isBusy = false
    @Published var baseURL = UserDefaults.standard.string(forKey: "apiBaseURL") ?? ""
    @Published var token = ""
    private let tokenKey = "ipa-prime-admin-token"

    init() { token = Keychain.read(tokenKey) ?? "" }

    func saveSettings() {
        UserDefaults.standard.set(baseURL.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "apiBaseURL")
        Keychain.save(token, key: tokenKey)
        status = "Settings saved on this device"
    }

    func loadApps() async {
        guard let url = URL(string: baseURL.trimmingCharacters(in: .whitespacesAndNewlines) + "/api/apps") else {
            status = "Enter your store URL in Settings"; return
        }
        isBusy = true
        defer { isBusy = false }
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw AdminError.server }
            apps = try JSONDecoder().decode(Catalog.self, from: data).apps
            status = "\(apps.count) apps in your library"
        } catch { status = "Could not load library: \(error.localizedDescription)" }
    }

    func upload(name: String, category: String, version: String, icon: String, description: String, fileURL: URL) async {
        guard let endpoint = URL(string: baseURL.trimmingCharacters(in: .whitespacesAndNewlines) + "/api/admin/apps") else { status = "Enter a valid store URL"; return }
        guard !token.isEmpty else { status = "Add your admin token in Settings"; return }
        isBusy = true
        defer { isBusy = false }
        do {
            let data = try Data(contentsOf: fileURL)
            var request = URLRequest(url: endpoint)
            request.httpMethod = "POST"
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            let boundary = "Boundary-\(UUID().uuidString)"
            request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
            var body = Data()
            func field(_ key: String, _ value: String) {
                body.append("--\(boundary)\r\n".data(using: .utf8)!)
                body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n\(value)\r\n".data(using: .utf8)!)
            }
            field("name", name); field("category", category); field("version", version)
            field("icon", icon); field("description", description)
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(fileURL.lastPathComponent)\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: application/octet-stream\r\n\r\n".data(using: .utf8)!)
            body.append(data); body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
            request.httpBody = body
            let (result, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
                let message = String(data: result, encoding: .utf8) ?? "Upload failed"
                throw AdminError.message(message)
            }
            status = "App uploaded successfully"
            await loadApps()
        } catch { status = "Upload failed: \(error.localizedDescription)" }
    }

    func delete(_ app: AppRecord) async {
        guard let url = URL(string: baseURL.trimmingCharacters(in: .whitespacesAndNewlines) + "/api/admin/apps/\(app.id)") else { return }
        var request = URLRequest(url: url); request.httpMethod = "DELETE"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw AdminError.server }
            await loadApps()
        } catch { status = "Delete failed: \(error.localizedDescription)" }
    }
}

struct Catalog: Codable { let apps: [AppRecord] }
enum AdminError: LocalizedError {
    case server, message(String)
    var errorDescription: String? {
        switch self { case .server: return "Server returned an error"; case .message(let text): return text }
    }
}

enum Keychain {
    static func save(_ value: String, key: String) {
        let data = Data(value.utf8)
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrAccount as String: key]
        SecItemDelete(query as CFDictionary)
        var item = query; item[kSecValueData as String] = data
        item[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        SecItemAdd(item as CFDictionary, nil)
    }
    static func read(_ key: String) -> String? {
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrAccount as String: key, kSecReturnData as String: true, kSecMatchLimit as String: kSecMatchLimitOne]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
}

struct ContentView: View {
    @StateObject private var store = AdminStore()
    @State private var showingUpload = false
    @State private var showingSettings = false
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                List {
                    Section {
                        HStack {
                            VStack(alignment: .leading, spacing: 5) {
                                Text("IPA PRIME").font(.system(size: 26, weight: .black, design: .rounded))
                                Text("ADMIN CONSOLE").font(.caption2.weight(.bold)).tracking(3).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(store.apps.count)").font(.title.bold().monospacedDigit())
                        }.padding(.vertical, 8)
                    }
                    Section("Library") {
                        ForEach(store.apps) { app in
                            HStack(spacing: 12) {
                                Text(app.icon).font(.largeTitle).frame(width: 48, height: 48).background(.thinMaterial, in: RoundedRectangle(cornerRadius: 13))
                                VStack(alignment: .leading) {
                                    Text(app.name).font(.headline)
                                    Text("\(app.category) · v\(app.version)").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Menu {
                                    Button("Delete app", role: .destructive) { Task { await store.delete(app) } }
                                } label: { Image(systemName: "ellipsis").foregroundStyle(.secondary).padding(8) }
                            }.listRowBackground(Color(.secondarySystemBackground))
                        }
                    }
                    Section { Text(store.status).font(.footnote).foregroundStyle(.secondary) }
                }
                .navigationTitle("Dashboard")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { showingUpload = true } label: { Image(systemName: "plus").fontWeight(.bold) }
                    }
                    ToolbarItem(placement: .topBarLeading) {
                        Button { showingSettings = true } label: { Image(systemName: "gearshape") }
                    }
                }
                .refreshable { await store.loadApps() }
            }.tabItem { Label("Library", systemImage: "square.grid.2x2") }.tag(0)

            NavigationStack {
                Form {
                    Section("Signing certificate") {
                        Label("Certificate is not stored in this app", systemImage: "lock.shield")
                        Text("Certificate replacement will be handled by a protected server-side signing workflow. Never import a P12 into a public app bundle or expose its password.")
                            .font(.footnote).foregroundStyle(.secondary)
                        Text("Current signing status: Not connected").foregroundStyle(.secondary)
                    }
                    Section("Store access") {
                        Text("The app can upload and manage IPA files. Certificate rotation requires a separately authorized server operation.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }.navigationTitle("Security")
            }.tabItem { Label("Security", systemImage: "lock.shield") }.tag(1)
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showingUpload) { UploadView(store: store) }
        .sheet(isPresented: $showingSettings) { SettingsView(store: store) }
        .task { await store.loadApps() }
    }
}

struct UploadView: View {
    @ObservedObject var store: AdminStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var category = "Utilities"
    @State private var version = "1.0"
    @State private var icon = "📱"
    @State private var description = ""
    @State private var pickedFile: URL?
    @State private var picker = false
    private let categories = ["Social", "Games", "Utilities", "Customization", "Productivity", "Education", "Other"]
    var body: some View {
        NavigationStack {
            Form {
                Section("App details") {
                    TextField("App name", text: $name)
                    Picker("Category", selection: $category) { ForEach(categories, id: \.self) { Text($0) } }
                    TextField("Version", text: $version)
                    TextField("Icon emoji", text: $icon)
                    TextField("Description", text: $description, axis: .vertical)
                }
                Section("IPA package") {
                    Button { picker = true } label: {
                        Label(pickedFile?.lastPathComponent ?? "Choose IPA file", systemImage: "doc.badge.plus")
                    }
                    if let pickedFile { Text(pickedFile.lastPathComponent).font(.caption).foregroundStyle(.secondary) }
                }
                Section { Button("Upload to IPA PRIME") {
                    guard let file = pickedFile else { store.status = "Choose an IPA file first"; return }
                    Task { await store.upload(name: name, category: category, version: version, icon: icon, description: description, fileURL: file); dismiss() }
                }.disabled(name.isEmpty || pickedFile == nil || store.isBusy) }
            }.navigationTitle("Add application")
                .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Close") { dismiss() } } }
                .fileImporter(isPresented: $picker, allowedContentTypes: [UTType(filenameExtension: "ipa") ?? .data]) { result in
                    if case .success(let url) = result { pickedFile = url }
                }
        }.preferredColorScheme(.dark)
    }
}

struct SettingsView: View {
    @ObservedObject var store: AdminStore
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            Form {
                Section("API endpoint") {
                    TextField("https://your-worker.workers.dev", text: $store.baseURL).keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                }
                Section("Admin token") {
                    SecureField("Private admin token", text: $store.token)
                    Text("Stored in this iPhone’s Keychain. Do not share it. For production, replace static tokens with individual admin sign-in and revocable sessions.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Section { Button("Save settings") { store.saveSettings(); dismiss() } }
            }.navigationTitle("Connection")
                .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Close") { dismiss() } } }
        }.preferredColorScheme(.dark)
    }
}
