import Foundation

enum SetFeel: String, Codable, CaseIterable, Identifiable {
    case easy
    case solid
    case heavy

    var id: String { rawValue }

    var title: String {
        switch self {
        case .easy: "Easy"
        case .solid: "Solid"
        case .heavy: "Heavy"
        }
    }
}
