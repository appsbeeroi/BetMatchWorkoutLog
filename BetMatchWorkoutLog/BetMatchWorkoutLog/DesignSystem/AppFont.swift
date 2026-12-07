import SwiftUI

enum AppFont {
    static func display(_ size: CGFloat) -> Font {
        .custom("Sora-ExtraBold", size: size)
    }

    static func title(_ size: CGFloat) -> Font {
        .custom("Sora-Bold", size: size)
    }

    static func figure(_ size: CGFloat) -> Font {
        .custom("Sora-SemiBold", size: size)
    }

    static func text(_ size: CGFloat) -> Font {
        .custom("Manrope-Regular", size: size)
    }

    static func medium(_ size: CGFloat) -> Font {
        .custom("Manrope-Medium", size: size)
    }

    static func strong(_ size: CGFloat) -> Font {
        .custom("Manrope-SemiBold", size: size)
    }

    static func label(_ size: CGFloat) -> Font {
        .custom("Manrope-Bold", size: size)
    }
}
