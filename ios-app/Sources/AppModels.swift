import Foundation

struct ReadyApp: Identifiable, Decodable {
    let id: String
    let name: String
    let version: String
    let category: String
    let description: String
    let manifestURL: URL?

    enum CodingKeys: String, CodingKey {
        case id, name, version, category, description
        case manifestURL = "manifest_url"
    }
}

enum AppSection: String, CaseIterable, Identifiable {
    case ready = "Ready Apps"
    case signer = "IPA Signer"
    case certificates = "Certificates"

    var id: String { rawValue }
}

struct CatalogResponse: Decodable {
    let apps: [ReadyApp]
}
