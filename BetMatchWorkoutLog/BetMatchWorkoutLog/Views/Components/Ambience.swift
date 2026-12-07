import SwiftUI

struct Snowflake {
    let x: Double
    let phase: Double
    let speed: Double
    let size: Double
    let drift: Double
    let alpha: Double

    static func field(count: Int, seed: UInt64) -> [Snowflake] {
        var state = seed
        func next() -> Double {
            state = state &* 6364136223846793005 &+ 1442695040888963407
            return Double(state >> 33) / Double(UInt64(1) << 31)
        }
        return (0..<count).map { _ in
            let depth = next()
            return Snowflake(
                x: next(),
                phase: next(),
                speed: 0.025 + depth * 0.05,
                size: 1.5 + depth * 3.5,
                drift: 6 + depth * 14,
                alpha: 0.25 + depth * 0.55
            )
        }
    }
}

struct SnowfallView: View {
    let flakes: [Snowflake]

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let time = timeline.date.timeIntervalSinceReferenceDate
                for flake in flakes {
                    let progress = (flake.phase + time * flake.speed).truncatingRemainder(dividingBy: 1)
                    let y = progress * (size.height + 20) - 10
                    let x = flake.x * size.width + sin(time * 0.7 + flake.phase * 6.28) * flake.drift
                    let rect = CGRect(x: x, y: y, width: flake.size, height: flake.size)
                    context.fill(Path(ellipseIn: rect), with: .color(Color(.frost).opacity(flake.alpha)))
                }
            }
        }
        .allowsHitTesting(false)
    }
}

struct SwingingOrnament: View {
    let image: ImageResource
    let height: CGFloat
    var phase: Double = 0

    var body: some View {
        TimelineView(.animation) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(height: height)
                .rotationEffect(.degrees(sin(time * 1.3 + phase) * 5), anchor: .top)
        }
        .allowsHitTesting(false)
    }
}

struct RuledPaper: View {
    var spacing: CGFloat = 34
    var marginX: CGFloat = 50

    var body: some View {
        Canvas { context, size in
            var y = spacing + 18
            while y < size.height {
                var line = Path()
                line.move(to: CGPoint(x: 0, y: y))
                line.addLine(to: CGPoint(x: size.width, y: y))
                context.stroke(line, with: .color(Color(.paperLine).opacity(0.55)), lineWidth: 1)
                y += spacing
            }
            var margin = Path()
            margin.move(to: CGPoint(x: marginX, y: 0))
            margin.addLine(to: CGPoint(x: marginX, y: size.height))
            context.stroke(margin, with: .color(Color(.berry).opacity(0.45)), lineWidth: 1.2)
        }
        .allowsHitTesting(false)
    }
}

struct SpiralBinding: View {
    var count = 9

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<count, id: \.self) { _ in
                ring
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 22)
    }

    private var ring: some View {
        ZStack(alignment: .bottom) {
            Capsule()
                .fill(LinearGradient(colors: [Color(.frost), Color(.mist)], startPoint: .top, endPoint: .bottom))
                .frame(width: 6, height: 22)
            Circle()
                .fill(Color(.navy))
                .frame(width: 9, height: 9)
                .offset(y: 6)
        }
        .frame(height: 22)
    }
}
