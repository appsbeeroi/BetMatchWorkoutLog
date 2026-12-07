import Foundation

enum TrainingPlace: String, Codable, CaseIterable, Identifiable {
    case gym
    case home

    var id: String { rawValue }

    var title: String {
        switch self {
        case .gym: "Gym"
        case .home: "Home"
        }
    }
}
