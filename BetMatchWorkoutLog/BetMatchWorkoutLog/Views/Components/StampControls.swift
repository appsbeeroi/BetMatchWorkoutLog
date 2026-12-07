import SwiftUI

struct StampChip: View {
    let title: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppFont.label(13))
                .tracking(1.1)
                .textCase(.uppercase)
                .foregroundStyle(isOn ? Color(.emerald) : Color(.mist))
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(stamp)
                .rotationEffect(.degrees(isOn ? -2.5 : 0))
        }
        .buttonStyle(PressableStyle())
        .animation(.spring(response: 0.35, dampingFraction: 0.6), value: isOn)
    }

    private var stamp: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(isOn ? Color(.emerald).opacity(0.12) : Color(.midnight).opacity(0.35))
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(isOn ? Color(.emerald) : Color(.hairline), lineWidth: 1.5)
            if isOn {
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .strokeBorder(Color(.emerald).opacity(0.5), lineWidth: 0.8)
                    .padding(3)
            }
        }
    }
}

struct StampSegment<Value: Hashable>: View {
    let options: [(value: Value, title: String)]
    let selected: Value
    let onSelect: (Value) -> Void
    @Namespace private var plate

    var body: some View {
        HStack(spacing: 4) {
            ForEach(options, id: \.value) { option in
                segment(option)
            }
        }
        .padding(4)
        .background(track)
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: selected)
    }

    private var track: some View {
        Capsule()
            .fill(Color(.midnight).opacity(0.55))
            .overlay(Capsule().strokeBorder(Color(.hairline), lineWidth: 1))
    }

    private func segment(_ option: (value: Value, title: String)) -> some View {
        let isOn = option.value == selected
        return Button {
            onSelect(option.value)
        } label: {
            Text(option.title)
                .font(AppFont.title(14))
                .foregroundStyle(isOn ? Color(.midnight) : Color(.mist))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background {
                    if isOn {
                        Capsule()
                            .fill(LinearGradient.emeraldGlow)
                            .matchedGeometryEffect(id: "plate", in: plate)
                    }
                }
        }
        .buttonStyle(PressableStyle())
    }
}

struct CounterStepper: View {
    let value: String
    let caption: String
    let onMinus: () -> Void
    let onPlus: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            SymbolCircleButton(systemName: "minus", size: 44, action: onMinus)
            VStack(spacing: 2) {
                Text(value)
                    .font(AppFont.display(30))
                    .foregroundStyle(Color(.frost))
                    .contentTransition(.numericText())
                Text(caption)
                    .font(AppFont.label(11))
                    .tracking(1.2)
                    .textCase(.uppercase)
                    .foregroundStyle(Color(.mist))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity)
            SymbolCircleButton(systemName: "plus", size: 44, action: onPlus)
        }
    }
}
