import SwiftUI

struct ContentView: View {
    @State private var apps: [ReadyApp] = []
    @State private var searchText = ""
    @State private var selectedCategory = "All"
    @State private var showFavorites = false
    @State private var showRecent = false
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var selectedApp: ReadyApp?
    @AppStorage("ipaPrimeFavoriteIDs") private var favoriteIDsRaw = ""
    @AppStorage("ipaPrimeRecentIDs") private var recentIDsRaw = ""
    @AppStorage("ipaPrimeLanguage") private var language = "en"

    private var isArabic: Bool { language == "ar" }

    private let electricBlue = Color(red: 0.15, green: 0.53, blue: 1.0)
    private let catalogURL = URL(string: "https://ipa-prime.pages.dev/api/apps")!

    private var recentIDs: [String] { recentIDsRaw.split(separator: "|").map(String.init) }

    private var favoriteIDs: Set<String> {
        Set(favoriteIDsRaw.split(separator: "|").map(String.init))
    }

    private var categories: [String] {
        ["All"] + Array(Set(apps.map(\.category))).sorted()
    }

    private var visibleApps: [ReadyApp] {
        apps.filter { app in
            let matchesSearch = searchText.isEmpty ||
                app.name.localizedCaseInsensitiveContains(searchText) ||
                app.description.localizedCaseInsensitiveContains(searchText) ||
                app.category.localizedCaseInsensitiveContains(searchText)
            let matchesCategory = selectedCategory == "All" || app.category == selectedCategory
            let matchesFavorites = !showFavorites || favoriteIDs.contains(app.id)
            let matchesRecent = !showRecent || recentIDs.contains(app.id)
            return matchesSearch && matchesCategory && matchesFavorites && matchesRecent
        }
    }

    var body: some View {
        ZStack {
            Color(red: 0.025, green: 0.045, blue: 0.075).ignoresSafeArea()
            VStack(spacing: 0) {
                header
                searchBar
                categoryPicker
                HStack {
                    Text(showFavorites ? (isArabic ? "المفضلة" : "YOUR FAVORITES") : showRecent ? (isArabic ? "شوهدت مؤخراً" : "RECENTLY OPENED") : (isArabic ? "مكتبة التطبيقات" : "APP LIBRARY"))
                        .font(.caption.weight(.bold)).tracking(1.5).foregroundStyle(.secondary)
                    Spacer()
                    Text(isArabic ? "\(visibleApps.count) تطبيق" : "\(visibleApps.count) APPS").font(.caption2.monospaced()).foregroundStyle(.secondary)
                }.padding(.horizontal, 18).padding(.vertical, 12)
                if isLoading && apps.isEmpty {
                    Spacer()
                    ProgressView(isArabic ? "جارٍ تحميل IPA PRIME…" : "Loading IPA PRIME…").tint(electricBlue)
                    Spacer()
                } else if visibleApps.isEmpty {
                    Spacer()
                    emptyState
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(visibleApps) { app in
                                appRow(app)
                            }
                        }.padding(.horizontal, 14).padding(.bottom, 18)
                    }
                    .refreshable { await loadApps() }
                }
                bottomBar
            }
        }
        .tint(electricBlue)
        .environment(\.layoutDirection, isArabic ? .rightToLeft : .leftToRight)
        .task { await loadApps() }
        .sheet(item: $selectedApp) { app in
            AppDetailView(app: app, isFavorite: favoriteIDs.contains(app.id), isArabic: isArabic, onFavorite: { toggleFavorite(app.id) })
                .presentationDetents([.medium, .large])
                .preferredColorScheme(.dark)
        }
        .alert("IPA PRIME", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
            Button("OK", role: .cancel) { errorMessage = nil }
        } message: { Text(errorMessage ?? "") }
    }

    private var header: some View {
        HStack(spacing: 11) {
            ZStack {
                RoundedRectangle(cornerRadius: 12).fill(electricBlue.opacity(0.16))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(electricBlue.opacity(0.6), lineWidth: 1))
                Image(systemName: "square.stack.3d.up.fill").font(.title3).foregroundStyle(electricBlue)
            }.frame(width: 42, height: 42)
            VStack(alignment: .leading, spacing: 1) {
                Text("IPA PRIME").font(.system(size: 22, weight: .black, design: .rounded)).tracking(1)
                Text(isArabic ? "مكتبة تطبيقات iOS" : "YOUR iOS APP LIBRARY").font(.system(size: 9, weight: .bold)).tracking(2).foregroundStyle(.secondary)
            }
            Spacer()
            Button { language = isArabic ? "en" : "ar" } label: {
                Text(isArabic ? "EN" : "عربي").font(.caption.bold()).padding(9)
                    .background(Color.white.opacity(0.07), in: Capsule())
            }
            Button { Task { await loadApps() } } label: {
                Image(systemName: "arrow.clockwise").font(.headline).padding(10)
                    .background(Color.white.opacity(0.07), in: Circle())
            }.disabled(isLoading)
        }.padding(.horizontal, 18).padding(.top, 14).padding(.bottom, 15)
    }

    private var searchBar: some View {
        HStack(spacing: 9) {
            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
            TextField(isArabic ? "ابحث عن التطبيقات والأدوات" : "Search apps and tools", text: $searchText)
                .textInputAutocapitalization(.never).autocorrectionDisabled()
            if !searchText.isEmpty {
                Button { searchText = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary) }
            }
        }.padding(13).background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 13))
            .overlay(RoundedRectangle(cornerRadius: 13).stroke(Color.white.opacity(0.08), lineWidth: 1))
            .padding(.horizontal, 14)
    }

    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(categories, id: \.self) { category in
                    Button { selectedCategory = category } label: {
                        Text(categoryLabel(category)).font(.caption.weight(.semibold))
                            .padding(.horizontal, 13).padding(.vertical, 8)
                            .background(selectedCategory == category ? electricBlue : Color.white.opacity(0.06), in: Capsule())
                            .foregroundStyle(selectedCategory == category ? .white : .secondary)
                    }
                }
            }.padding(.horizontal, 14)
        }.padding(.top, 13)
    }

    private func categoryLabel(_ category: String) -> String {
        guard isArabic else { return category }
        let labels = ["All": "الكل", "Social": "اجتماعي", "Games": "ألعاب", "Utilities": "أدوات", "Customization": "تخصيص", "Productivity": "إنتاجية", "Education": "تعليم", "Other": "أخرى"]
        return labels[category] ?? category
    }

    private func appRow(_ app: ReadyApp) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 13).fill(electricBlue.opacity(0.14))
                Text(app.icon ?? "📱").font(.system(size: 25))
            }.frame(width: 52, height: 52)
            VStack(alignment: .leading, spacing: 4) {
                Text(app.name).font(.subheadline.weight(.bold)).lineLimit(1)
                Text("\(app.category)  ·  v\(app.version)").font(.caption2).foregroundStyle(.secondary)
                Text(app.description).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
            }
            Spacer(minLength: 2)
            VStack(spacing: 7) {
                Button { toggleFavorite(app.id) } label: {
                    Image(systemName: favoriteIDs.contains(app.id) ? "heart.fill" : "heart")
                        .foregroundStyle(favoriteIDs.contains(app.id) ? .pink : .secondary)
                }
                if let url = app.downloadURL {
                    Link(destination: url) {
                        Text("GET").font(.caption2.weight(.black)).padding(.horizontal, 11).padding(.vertical, 7)
                            .background(electricBlue, in: Capsule()).foregroundStyle(.white)
                    }
                }
            }
        }
        .padding(12).background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.07), lineWidth: 1))
        .contentShape(Rectangle()).onTapGesture { recordRecent(app.id); selectedApp = app }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: showFavorites ? "heart" : showRecent ? "clock.arrow.circlepath" : "square.grid.2x2")
                .font(.system(size: 36)).foregroundStyle(electricBlue)
            Text(showFavorites ? (isArabic ? "لا توجد مفضلة بعد" : "No favorites yet") : showRecent ? (isArabic ? "لا توجد تطبيقات حديثة" : "No recent apps") : (isArabic ? "المكتبة فارغة" : "Your library is empty"))
                .font(.headline)
            Text(showFavorites ? (isArabic ? "اضغط القلب لحفظ التطبيق هنا." : "Tap the heart on an app to save it here.") : showRecent ? (isArabic ? "التطبيقات التي تفتحها ستظهر هنا." : "Apps you open will appear here.") : (isArabic ? "التطبيقات التي ينشرها المدير ستظهر هنا." : "Apps published by the administrator will appear here."))
                .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Button(isArabic ? "تحديث المكتبة" : "Refresh library") { Task { await loadApps() } }
                .buttonStyle(.borderedProminent).padding(.top, 5)
        }.padding(28)
    }

    private var bottomBar: some View {
        HStack {
            Button { showFavorites = false; showRecent = false; selectedCategory = "All" } label: {
                Label(isArabic ? "المكتبة" : "Library", systemImage: "square.grid.2x2.fill")
                    .foregroundColor(showFavorites || showRecent ? Color.secondary : electricBlue)
            }
            Spacer()
            Button { showFavorites = true; showRecent = false; selectedCategory = "All" } label: {
                Label(isArabic ? "المفضلة" : "Favorites", systemImage: "heart.fill")
                    .foregroundColor(showFavorites ? electricBlue : Color.secondary)
            }
            Spacer()
            Button { showRecent = true; showFavorites = false; selectedCategory = "All" } label: {
                Label(isArabic ? "الأخيرة" : "Recent", systemImage: "clock.arrow.circlepath")
                    .foregroundColor(showRecent ? electricBlue : Color.secondary)
            }
        }.font(.caption.weight(.semibold)).padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 9)
            .background(.ultraThinMaterial)
    }

    private func recordRecent(_ id: String) {
        var ids = recentIDs.filter { $0 != id }
        ids.insert(id, at: 0)
        recentIDsRaw = ids.prefix(20).joined(separator: "|")
    }

    private func toggleFavorite(_ id: String) {
        var ids = favoriteIDs
        if ids.contains(id) { ids.remove(id) } else { ids.insert(id) }
        favoriteIDsRaw = ids.sorted().joined(separator: "|")
    }

    private func loadApps() async {
        isLoading = true
        defer { isLoading = false }
        do {
            var request = URLRequest(url: catalogURL)
            request.cachePolicy = .reloadIgnoringLocalCacheData
            let (data, response) = try await URLSession.shared.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else {
                throw URLError(.badServerResponse)
            }
            apps = try JSONDecoder().decode(CatalogResponse.self, from: data).apps
        } catch {
            errorMessage = "Couldn't load the app catalog. Check your connection and try again."
        }
    }
}

private struct AppDetailView: View {
    let app: ReadyApp
    let isFavorite: Bool
    let isArabic: Bool
    let onFavorite: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(spacing: 13) {
                Text(app.icon ?? "📱").font(.system(size: 38)).frame(width: 66, height: 66)
                    .background(Color.blue.opacity(0.15), in: RoundedRectangle(cornerRadius: 16))
                VStack(alignment: .leading, spacing: 4) {
                    Text(app.name).font(.title3.bold())
                    Text("\(app.category) · v\(app.version)").font(.caption).foregroundStyle(.secondary)
                    if let size = app.size { Text(size).font(.caption2).foregroundStyle(.secondary) }
                }
            }
            Text(app.description).font(.subheadline).foregroundStyle(.secondary)
            HStack {
                if let url = app.downloadURL {
                    Link(destination: url) {
                        Label(isArabic ? "تحميل IPA" : "Download IPA", systemImage: "arrow.down.circle.fill")
                            .frame(maxWidth: .infinity).padding(12)
                    }.buttonStyle(.borderedProminent)
                }
                Button(action: onFavorite) {
                    Label(isFavorite ? (isArabic ? "محفوظ" : "Saved") : (isArabic ? "المفضلة" : "Favorite"), systemImage: isFavorite ? "heart.fill" : "heart")
                        .padding(12)
                }.buttonStyle(.bordered)
            }
            if let manifest = app.manifestURL {
                Link(destination: URL(string: "itms-services://?action=download-manifest&url=\(manifest.absoluteString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")")!) {
                    Label(isArabic ? "تثبيت تطبيق موقّع" : "Install signed app", systemImage: "iphone")
                }.font(.caption.weight(.semibold))
            }
            Text("Downloading an IPA does not bypass Apple's signing or installation requirements.")
                .font(.caption2).foregroundStyle(.tertiary)
            Spacer(minLength: 0)
        }.padding(22).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Color(red: 0.025, green: 0.045, blue: 0.075))
    }
}
