import SwiftUI

enum Metrics {
    static let headerTop: CGFloat = 16
    static let side: CGFloat = 20
    static let card: CGFloat = 24
    static let field: CGFloat = 16
    static let bottomRoom: CGFloat = 32
}

@MainActor
extension LinearGradient {
    static var emeraldGlow: LinearGradient {
        LinearGradient(
            colors: [Color(.emeraldSoft), Color(.emerald), Color(.emeraldDeep)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static var panelSheen: LinearGradient {
        LinearGradient(
            colors: [Color(.panelRaised), Color(.panel)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static var rim: LinearGradient {
        LinearGradient(
            colors: [Color(.frost).opacity(0.22), Color(.frost).opacity(0.02)],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}
