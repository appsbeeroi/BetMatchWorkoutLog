import Foundation

struct ExerciseName: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var isBuiltIn: Bool
    var isHidden: Bool

    static let builtInTitles = [
        "Bench Press", "Incline Bench Press", "Dumbbell Press", "Overhead Press", "Push Press",
        "Back Squat", "Front Squat", "Goblet Squat", "Bulgarian Split Squat", "Lunge",
        "Deadlift", "Romanian Deadlift", "Sumo Deadlift", "Hip Thrust", "Leg Press",
        "Leg Curl", "Leg Extension", "Calf Raise", "Barbell Row", "Dumbbell Row",
        "Seated Cable Row", "Lat Pulldown", "Pull-Up", "Chin-Up", "Dip",
        "Push-Up", "Lateral Raise", "Face Pull", "Shrug", "Biceps Curl",
        "Hammer Curl", "Triceps Pushdown", "Skull Crusher", "Kettlebell Swing", "Plank"
    ]
}
