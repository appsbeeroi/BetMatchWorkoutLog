import Foundation

struct PlateLoad {
    let perSide: [Double]
    let loaded: Double
    let remainder: Double
}

enum PlateCalculator {
    static func load(target: Double, bar: Double, plates: [Double]) -> PlateLoad {
        guard target > bar else {
            return PlateLoad(perSide: [], loaded: bar, remainder: 0)
        }
        var side = (target - bar) / 2
        var stack: [Double] = []
        for plate in plates.sorted(by: >) {
            while side + 0.0001 >= plate {
                stack.append(plate)
                side -= plate
            }
        }
        let loaded = bar + stack.reduce(0, +) * 2
        return PlateLoad(perSide: stack, loaded: loaded, remainder: max(0, target - loaded))
    }
}
