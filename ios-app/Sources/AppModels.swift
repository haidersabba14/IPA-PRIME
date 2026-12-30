import Foundation

struct ReadyApp: Identifiable, Decodable {
    let id: String
    let name: String
    let version: String
    let category: String
    let description: String
    let icon: String?
    let size: String?
    let downloadURL: URL?
    let manifestURL: URL?

    enum CodingKeys: String, CodingKey {
        case id, name, version, category, description, icon, size
        case downloadURL = "downloadUrl"
        case manifestURL = "installUrl"
    }
}

struct CatalogResponse: Decodable {
    let apps: [ReadyApp]
}
