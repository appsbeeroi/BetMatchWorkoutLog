import SwiftUI

struct BarbellProgressView: View {
    let progress: Double

    var body: some View {
        HStack(spacing: 4) {
            collar
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    track
                    fill(width: proxy.size.width)
                    plate
                        .offset(x: max(0, proxy.size.width * progress - 13))
                }
                .frame(height: 30)
            }
            .frame(height: 30)
            collar
        }
    }

    private var collar: some View {
        RoundedRectangle(cornerRadius: 2.5, style: .continuous)
            .fill(LinearGradient(colors: [Color(.frost), Color(.mist)], startPoint: .top, endPoint: .bottom))
            .frame(width: 6, height: 22)
    }

    private var track: some View {
        Capsule()
            .fill(Color(.midnight).opacity(0.65))
            .overlay(Capsule().strokeBorder(Color(.hairline), lineWidth: 1))
            .frame(height: 8)
    }

    private func fill(width: CGFloat) -> some View {
        Capsule()
            .fill(LinearGradient(colors: [Color(.emeraldDeep), Color(.emerald), Color(.emeraldSoft)], startPoint: .leading, endPoint: .trailing))
            .frame(width: max(8, width * progress), height: 8)
            .shadow(color: Color(.emerald).opacity(0.6), radius: 8)
    }

    private var plate: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [Color(.gold), Color(.gold).opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing))
            Circle()
                .strokeBorder(Color.white.opacity(0.45), lineWidth: 1)
                .padding(4)
            Circle()
                .fill(Color(.navy))
                .frame(width: 8, height: 8)
        }
        .frame(width: 26, height: 26)
        .shadow(color: Color(.gold).opacity(0.5), radius: 8)
    }
}
