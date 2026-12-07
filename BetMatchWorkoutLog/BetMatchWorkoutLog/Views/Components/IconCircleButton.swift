import SwiftUI

struct IconCircleButton: View {
    let icon: ImageResource
    var tint: Color = Color(.frost)
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(icon)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 22, height: 22)
                .foregroundStyle(tint)
                .frame(width: 46, height: 46)
                .background(circleBackground)
        }
        .buttonStyle(PressableStyle())
    }

    private var circleBackground: some View {
        Circle()
            .fill(LinearGradient.panelSheen)
            .overlay(Circle().strokeBorder(LinearGradient.rim, lineWidth: 1))
    }
}

struct SymbolCircleButton: View {
    let systemName: String
    var size: CGFloat = 40
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: size * 0.36, weight: .bold))
                .foregroundStyle(Color(.frost))
                .frame(width: size, height: size)
                .background(circleBackground)
        }
        .buttonStyle(PressableStyle())
    }

    private var circleBackground: some View {
        Circle()
            .fill(Color(.midnight).opacity(0.6))
            .overlay(Circle().strokeBorder(Color(.hairline), lineWidth: 1))
    }
}
