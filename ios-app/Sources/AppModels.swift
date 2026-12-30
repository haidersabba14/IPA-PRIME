import Foundation

struct ReadyApp: Identifiable, Decodable {
    let id: String
    let name: String
    let version: String
    let category: String
    let description: String
    let icon: String?
    let size: String?
    private let downloadPath: String?
    let manifestURL: URL?

    var downloadURL: URL? {
        guard let downloadPath, !downloadPath.isEmpty else { return nil }
        return URL(string: downloadPath, relativeTo: URL(string: "https://ipa-prime.pages.dev"))?.absoluteURL
    }

    enum CodingKeys: String, CodingKey {
        case id, name, version, category, description, icon, size
        case downloadPath = "downloadUrl"
        case manifestURL = "installUrl"
    }
}

struct CatalogResponse: Decodable {
    let apps: [ReadyApp]
}
