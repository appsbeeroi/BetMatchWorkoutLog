import SwiftUI

struct NibSwitch: View {
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule()
                    .fill(isOn ? AnyShapeStyle(LinearGradient.emeraldGlow) : AnyShapeStyle(Color(.midnight)))
                    .overlay(Capsule().strokeBorder(isOn ? Color.white.opacity(0.3) : Color(.hairline), lineWidth: 1))
                knob
                    .padding(3)
            }
            .frame(width: 58, height: 32)
            .animation(.spring(response: 0.35, dampingFraction: 0.65), value: isOn)
        }
        .buttonStyle(PressableStyle())
    }

    private var knob: some View {
        ZStack {
            Circle()
                .fill(Color(.frost))
                .shadow(color: .black.opacity(0.3), radius: 3, y: 2)
            Image(.iconSnowflake)
                .renderingMode(.template)
                .resizable()
                .frame(width: 14, height: 14)
                .foregroundStyle(isOn ? Color(.emeraldDeep) : Color(.mist))
                .rotationEffect(.degrees(isOn ? 60 : 0))
        }
        .frame(width: 26, height: 26)
    }
}
