import SwiftUI

struct JournalTabBar: View {
    let tabs: [JournalTab]
    let selected: JournalTab
    let onSelect: (JournalTab) -> Void
    @Namespace private var ornament

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(tabs) { tab in
                item(tab)
            }
        }
        .padding(.horizontal, 6)
        .frame(height: 78, alignment: .top)
        .background(barBackground)
        .overlay(alignment: .top) { garland }
        .padding(.horizontal, 14)
        .padding(.bottom, 4)
        .animation(.spring(response: 0.5, dampingFraction: 0.74), value: selected)
    }

    private var barBackground: some View {
        RoundedRectangle(cornerRadius: 30, style: .continuous)
            .fill(Color(.midnight).opacity(0.94))
            .overlay {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .strokeBorder(LinearGradient.rim, lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.45), radius: 24, y: 12)
    }

    private var garland: some View {
        Capsule()
            .fill(LinearGradient(colors: [Color(.gold).opacity(0), Color(.gold).opacity(0.7), Color(.gold).opacity(0)], startPoint: .leading, endPoint: .trailing))
            .frame(height: 1.5)
            .padding(.horizontal, 26)
            .padding(.top, 5)
    }

    private func item(_ tab: JournalTab) -> some View {
        let isOn = tab == selected
        return Button {
            onSelect(tab)
        } label: {
            ZStack(alignment: .top) {
                if isOn {
                    hangingPlate(tab)
                } else {
                    restingIcon(tab)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 78, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
    }

    private func restingIcon(_ tab: JournalTab) -> some View {
        VStack(spacing: 5) {
            Image(tab.icon)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 25, height: 25)
            Text(tab.title)
                .font(AppFont.label(10.5))
                .fixedSize()
        }
        .foregroundStyle(Color(.mist))
        .padding(.top, 20)
        .transition(.opacity.combined(with: .scale(scale: 0.8)))
    }

    private func hangingPlate(_ tab: JournalTab) -> some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color(.frost).opacity(0.55))
                .frame(width: 1.2, height: 7)
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(Color(.gold))
                .frame(width: 13, height: 6)
            plateDisc(tab)
            Text(tab.title)
                .font(AppFont.label(10.5))
                .foregroundStyle(Color(.frost))
                .fixedSize()
                .padding(.top, 3)
        }
        .padding(.top, 5)
        .matchedGeometryEffect(id: "ornament", in: ornament)
        .keyframeAnimator(initialValue: 0.0, trigger: selected) { content, angle in
            content.rotationEffect(.degrees(angle), anchor: .top)
        } keyframes: { _ in
            SpringKeyframe(14, duration: 0.16)
            SpringKeyframe(-8, duration: 0.28)
            SpringKeyframe(4, duration: 0.26)
            SpringKeyframe(0, duration: 0.3)
        }
    }

    private func plateDisc(_ tab: JournalTab) -> some View {
        ZStack {
            Circle()
                .fill(LinearGradient.emeraldGlow)
            Circle()
                .strokeBorder(Color.white.opacity(0.35), lineWidth: 1)
                .padding(3)
            Image(tab.iconFill)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 20, height: 20)
                .foregroundStyle(Color(.midnight))
        }
        .frame(width: 42, height: 42)
        .shadow(color: Color(.emerald).opacity(0.55), radius: 10, y: 4)
    }
}
