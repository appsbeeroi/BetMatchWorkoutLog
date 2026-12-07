import SwiftUI

struct PageFlipModifier: ViewModifier {
    let angle: Double
    let lift: CGFloat
    let scale: CGFloat
    let fade: Double

    func body(content: Content) -> some View {
        content
            .rotation3DEffect(.degrees(angle), axis: (x: 1, y: 0, z: 0), anchor: .top, perspective: 0.55)
            .scaleEffect(scale, anchor: .top)
            .offset(y: lift)
            .opacity(fade)
    }
}

extension AnyTransition {
    static var pageFlip: AnyTransition {
        .asymmetric(
            insertion: .modifier(
                active: PageFlipModifier(angle: -6, lift: 46, scale: 0.96, fade: 0),
                identity: PageFlipModifier(angle: 0, lift: 0, scale: 1, fade: 1)
            ),
            removal: .modifier(
                active: PageFlipModifier(angle: 82, lift: -12, scale: 1, fade: 0),
                identity: PageFlipModifier(angle: 0, lift: 0, scale: 1, fade: 1)
            )
        )
    }

    static var slipIn: AnyTransition {
        .asymmetric(
            insertion: .modifier(
                active: PageFlipModifier(angle: -24, lift: 160, scale: 0.9, fade: 0),
                identity: PageFlipModifier(angle: 0, lift: 0, scale: 1, fade: 1)
            ),
            removal: .opacity.combined(with: .offset(y: 60))
        )
    }
}
