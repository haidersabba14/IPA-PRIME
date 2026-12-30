import SwiftUI
import UniformTypeIdentifiers
import UIKit

struct ContentView: View {
    @State private var selection: AppSection = .ready
    @State private var searchText = ""
    @State private var selectedIPA: URL?
    @State private var selectedCertificate: URL?
    @State private var selectedProfile: URL?
    @State private var showingIPAImporter = false
    @State private var showingCertificateImporter = false
    @State private var showingProfileImporter = false
    @State private var apps: [ReadyApp] = []
    @State private var loading = false
    @State private var errorMessage: String?

    private let electricBlue = Color(red: 0.20, green: 0.55, blue: 1.0)
    private let catalogURL = URL(string: "https://ipa-prime.pages.dev/api/apps")!

    var body: some View {
        ZStack {
            Color(red: 0.035, green: 0.035, blue: 0.04).ignoresSafeArea()
            VStack(spacing: 0) {
                header
                Picker("Section", selection: $selection) {
                    ForEach(AppSection.allCases) { section in
                        Text(section.rawValue).tag(section)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.bottom, 14)

                Group {
                    switch selection {
                    case .ready: readyApps
                    case .signer: signer
                    case .certificates: certificates
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .tint(electricBlue)
        .task { await loadApps() }
        .fileImporter(isPresented: $showingIPAImporter, allowedContentTypes: [.data], allowsMultipleSelection: false) { result in
            selectedIPA = try? result.get().first
        }
        .fileImporter(isPresented: $showingCertificateImporter, allowedContentTypes: [.data], allowsMultipleSelection: false) { result in
            selectedCertificate = try? result.get().first
        }
        .fileImporter(isPresented: $showingProfileImporter, allowedContentTypes: [.data], allowsMultipleSelection: false) { result in
            selectedProfile = try? result.get().first
        }
        .alert("Notice", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
            Button("OK", role: .cancel) { errorMessage = nil }
        } message: { Text(errorMessage ?? "") }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Image(systemName: "shield.lefthalf.filled").foregroundStyle(electricBlue).font(.title2)
                Text("IPA PRIME").font(.system(size: 25, weight: .black, design: .rounded))
                Spacer()
                Text("BETA").font(.caption2.bold()).padding(.horizontal, 9).padding(.vertical, 5)
                    .background(electricBlue.opacity(0.16)).foregroundStyle(electricBlue).clipShape(Capsule())
            }
            Text("Your apps. Your library. Your control.")
                .font(.caption).foregroundStyle(.secondary)
        }
        .padding(.horizontal, 20).padding(.top, 18).padding(.bottom, 18)
    }

    private var readyApps: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Search apps", text: $searchText)
            }
            .padding(12).background(Color.white.opacity(0.06)).clipShape(RoundedRectangle(cornerRadius: 13))
            .padding(.horizontal)
            if loading { ProgressView("Loading catalog…").tint(electricBlue).padding(.top, 30) }
            else if apps.isEmpty {
                emptyState("square.grid.2x2", title: "No apps available", detail: "The catalog is empty or temporarily unreachable. Add authorized IPA entries to the connected catalog.")
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(apps.filter { searchText.isEmpty || $0.name.localizedCaseInsensitiveContains(searchText) }) { app in
                            HStack(spacing: 13) {
                                RoundedRectangle(cornerRadius: 12).fill(electricBlue.opacity(0.14)).frame(width: 48, height: 48)
                                    .overlay(Image(systemName: "app.fill").foregroundStyle(electricBlue).font(.title3))
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(app.name).font(.headline)
                                    Text("\(app.category) • v\(app.version)").font(.caption).foregroundStyle(.secondary)
                                    Text(app.description).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
                                }
                                Spacer()
                                if let url = app.manifestURL {
                                    Button("Install") { openInstall(url) }
                                        .font(.caption.bold()).buttonStyle(.borderedProminent)
                                } else {
                                    Text("Unavailable").font(.caption2).foregroundStyle(.secondary)
                                }
                            }
                            .padding(12).background(Color.white.opacity(0.045)).clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                    }.padding(.horizontal)
                }
            }
            Spacer(minLength: 0)
            Button { Task { await loadApps() } } label: {
                Label("Refresh catalog", systemImage: "arrow.clockwise").frame(maxWidth: .infinity)
            }.buttonStyle(.bordered).padding(.horizontal).padding(.bottom, 10)
        }
    }

    private var signer: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Sign an IPA").font(.title2.bold())
                Text("Import your own app and signing files. This iOS client currently prepares and validates the selected files; cryptographic signing requires a separate trusted signing environment.")
                    .font(.subheadline).foregroundStyle(.secondary)
                fileRow("IPA file", value: selectedIPA?.lastPathComponent, action: { showingIPAImporter = true })
                fileRow("P12 certificate", value: selectedCertificate?.lastPathComponent, action: { showingCertificateImporter = true })
                fileRow("Provisioning profile", value: selectedProfile?.lastPathComponent, action: { showingProfileImporter = true })
                Label("Never upload private keys or passwords to a public repository.", systemImage: "lock.fill")
                    .font(.caption).foregroundStyle(electricBlue).padding(.top, 6)
                Text("Signing engine: not configured").font(.caption.bold()).foregroundStyle(.secondary)
                    .padding().frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white.opacity(0.05)).clipShape(RoundedRectangle(cornerRadius: 12))
            }.padding()
        }
    }

    private var certificates: some View {
        VStack(spacing: 14) {
            emptyState("key.horizontal", title: "Certificate vault", detail: "Certificate files selected in the Signer section are not uploaded or stored in this app yet. Secure Keychain-backed storage will be added with the signing workflow.")
            Spacer()
        }.padding(.top, 30)
    }

    private func fileRow(_ title: String, value: String?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: "doc.badge.plus").foregroundStyle(electricBlue)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).foregroundStyle(.primary).fontWeight(.semibold)
                    Text(value ?? "Choose file").font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(.secondary)
            }.padding(14).background(Color.white.opacity(0.055)).clipShape(RoundedRectangle(cornerRadius: 13))
        }
    }

    private func emptyState(_ symbol: String, title: String, detail: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: symbol).font(.system(size: 34)).foregroundStyle(electricBlue)
            Text(title).font(.headline)
            Text(detail).font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }.padding(28)
    }

    private func loadApps() async {
        loading = true
        defer { loading = false }
        do {
            let (data, _) = try await URLSession.shared.data(from: catalogURL)
            let response = try JSONDecoder().decode(CatalogResponse.self, from: data)
            apps = response.apps
        } catch {
            apps = []
        }
    }

    private func openInstall(_ manifest: URL) {
        guard manifest.scheme == "https",
              let url = URL(string: "itms-services://?action=download-manifest&url=\(manifest.absoluteString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")") else {
            errorMessage = "Invalid HTTPS manifest URL."
            return
        }
        UIApplication.shared.open(url)
    }
}
