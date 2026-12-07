import Foundation

enum WeightUnit: String, Codable, CaseIterable, Identifiable {
    case kg
    case lb

    var id: String { rawValue }

    var title: String { rawValue }

    var plates: [Double] {
        switch self {
        case .kg: [25, 20, 15, 10, 5, 2.5, 1.25]
        case .lb: [45, 35, 25, 10, 5, 2.5]
        }
    }

    var barOptions: [Double] {
        switch self {
        case .kg: [20, 15, 10, 7]
        case .lb: [45, 35, 25, 15]
        }
    }

    var defaultBar: Double {
        switch self {
        case .kg: 20
        case .lb: 45
        }
    }
}
