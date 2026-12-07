import SwiftUI

struct TornEdgeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let depth: CGFloat = 6
        let count = max(1, Int(rect.width / 11))
        let step = rect.width / CGFloat(count)
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + depth))
        for index in 0..<count {
            let x = rect.minX + CGFloat(index) * step
            path.addLine(to: CGPoint(x: x + step / 2, y: rect.minY))
            path.addLine(to: CGPoint(x: x + step, y: rect.minY + depth))
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - 20))
        path.addQuadCurve(to: CGPoint(x: rect.maxX - 20, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + 20, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - 20), control: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct SlipActiveKey: PreferenceKey {
    static let defaultValue = false

    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

struct SlipButtonStyle: ButtonStyle {
    let role: Slip.Role
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFont.title(16))
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, role == .quiet ? 10 : 15)
            .background {
                if role != .quiet {
                    Capsule().fill(fill)
                }
            }
            .opacity(isEnabled ? 1 : 0.35)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }

    private var foreground: Color {
        switch role {
        case .primary: Color(.paper)
        case .destructive: .white
        case .quiet: Color(.paperInk).opacity(0.6)
        }
    }

    private var fill: Color {
        switch role {
        case .primary: Color(.paperInk)
        case .destructive: Color(.berry)
        case .quiet: .clear
        }
    }
}

struct SlipCard: View {
    let slip: Slip
    @Binding var text: String
    let dismiss: () -> Void
    @FocusState private var isFieldFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            tagRow
            textBlock
            fieldBlock
            actionsBlock
        }
        .padding(.horizontal, 22)
        .padding(.top, 30)
        .padding(.bottom, 20)
        .background(paper)
        .overlay(alignment: .topTrailing) { stampMark }
        .rotationEffect(.degrees(-1.2))
        .padding(.horizontal, 26)
    }

    private var paper: some View {
        TornEdgeShape()
            .fill(Color(.paper))
            .shadow(color: .black.opacity(0.45), radius: 30, y: 18)
    }

    private var stampMark: some View {
        Image(.iconStamp)
            .renderingMode(.template)
            .resizable()
            .frame(width: 34, height: 34)
            .foregroundStyle(Color(.paperLine))
            .rotationEffect(.degrees(14))
            .padding(.top, 22)
            .padding(.trailing, 20)
    }

    private var tagRow: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(Color(.emerald))
                .frame(width: 8, height: 8)
            Text("Journal note")
                .font(AppFont.label(11))
                .tracking(1.4)
                .textCase(.uppercase)
                .foregroundStyle(Color(.paperInk).opacity(0.5))
        }
    }

    private var textBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(slip.title)
                .font(AppFont.title(22))
                .foregroundStyle(Color(.paperInk))
                .fixedSize(horizontal: false, vertical: true)
            Text(slip.message)
                .font(AppFont.medium(15))
                .foregroundStyle(Color(.paperInk).opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.trailing, 36)
    }

    @ViewBuilder
    private var fieldBlock: some View {
        if let placeholder = slip.fieldPlaceholder {
            VStack(alignment: .leading, spacing: 6) {
                TextField("", text: $text, prompt: Text(placeholder).foregroundStyle(Color(.paperInk).opacity(0.35)))
                    .font(AppFont.strong(18))
                    .foregroundStyle(Color(.paperInk))
                    .tint(Color(.emeraldDeep))
                    .textInputAutocapitalization(slip.requiredText == nil ? .words : .characters)
                    .autocorrectionDisabled()
                    .focused($isFieldFocused)
                Rectangle()
                    .fill(Color(.paperLine))
                    .frame(height: 1.5)
            }
            .onAppear { isFieldFocused = true }
        }
    }

    private var actionsBlock: some View {
        VStack(spacing: 8) {
            ForEach(slip.actions) { action in
                Button {
                    let value = text
                    dismiss()
                    action.handler(value)
                } label: {
                    Text(action.title)
                }
                .buttonStyle(SlipButtonStyle(role: action.role))
                .disabled(isLocked(action))
            }
        }
        .padding(.top, 4)
    }

    private func isLocked(_ action: Slip.Action) -> Bool {
        guard action.role != .quiet else { return false }
        let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if let required = slip.requiredText {
            return value.uppercased() != required
        }
        return slip.fieldPlaceholder != nil && value.isEmpty
    }
}

struct SlipModifier: ViewModifier {
    @Binding var slip: Slip?
    @Binding var text: String

    func body(content: Content) -> some View {
        content
            .overlay {
                ZStack {
                    if slip != nil {
                        Color(.midnight)
                            .opacity(0.74)
                            .ignoresSafeArea()
                            .transition(.opacity)
                    }
                    if let slip {
                        SlipCard(slip: slip, text: $text) {
                            self.slip = nil
                            text = ""
                        }
                        .id(slip.id)
                        .transition(.slipIn)
                    }
                }
                .animation(.spring(response: 0.45, dampingFraction: 0.8), value: slip?.id)
            }
            .preference(key: SlipActiveKey.self, value: slip != nil)
    }
}

extension View {
    func slip(_ slip: Binding<Slip?>, text: Binding<String>) -> some View {
        modifier(SlipModifier(slip: slip, text: text))
    }
}
