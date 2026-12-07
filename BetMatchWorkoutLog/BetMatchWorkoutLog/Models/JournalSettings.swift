import Foundation

struct JournalSettings: Codable, Hashable {
    var unit: WeightUnit = .kg
    var usualPlace: TrainingPlace = .gym
    var usualSpot = ""
    var soundsOn = true
    var barWeight: Double = 20
    var weekStartsMonday = true
    var weeklyAim = 3
    var watchedExercise = ""
    var hasFinishedIntro = false
}
