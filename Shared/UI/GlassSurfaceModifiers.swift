import SwiftUI

extension View {
    @ViewBuilder
    func icvGlassCapsule(interactive: Bool = false, fallback: Color = Color(uiColor: .secondarySystemGroupedBackground)) -> some View {
        if #available(iOS 26.0, *) {
            if interactive {
                self.glassEffect(.regular.interactive(), in: .capsule)
            } else {
                self.glassEffect(.regular, in: .capsule)
            }
        } else {
            self.background(fallback, in: Capsule())
        }
    }

    @ViewBuilder
    func icvGlassRoundedRect(
        cornerRadius: CGFloat = 12,
        interactive: Bool = false,
        fallback: Color = Color(uiColor: .secondarySystemGroupedBackground)
    ) -> some View {
        if #available(iOS 26.0, *) {
            if interactive {
                self.glassEffect(.regular.interactive(), in: RoundedRectangle(cornerRadius: cornerRadius))
            } else {
                self.glassEffect(.regular, in: RoundedRectangle(cornerRadius: cornerRadius))
            }
        } else {
            self.background(fallback, in: RoundedRectangle(cornerRadius: cornerRadius))
        }
    }
}
