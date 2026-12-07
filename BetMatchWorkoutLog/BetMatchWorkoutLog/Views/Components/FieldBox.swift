import SwiftUI

struct FieldBox: View {
    let title: String
    let prompt: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default
    var suffix: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(AppFont.label(11))
                .tracking(1.2)
                .textCase(.uppercase)
                .foregroundStyle(Color(.mist))
            inputRow
        }
    }

    private var inputRow: some View {
        HStack(spacing: 8) {
            TextField("", text: $text, prompt: Text(prompt).foregroundStyle(Color(.mist).opacity(0.55)))
                .font(AppFont.strong(17))
                .foregroundStyle(Color(.frost))
                .tint(Color(.emerald))
                .keyboardType(keyboard)
                .autocorrectionDisabled()
            if let suffix {
                Text(suffix)
                    .font(AppFont.figure(14))
                    .foregroundStyle(Color(.mist))
            }
        }
        .padding(.horizontal, Metrics.field)
        .padding(.vertical, 15)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.midnight).opacity(0.55))
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color(.hairline), lineWidth: 1)
                }
        }
    }
}

struct SuggestionChip: View {
    let title: String
    var onPaper = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppFont.strong(14))
                .foregroundStyle(onPaper ? Color(.paperInk) : Color(.frost))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background {
                    Capsule()
                        .fill(onPaper ? Color(.paperLine).opacity(0.6) : Color(.panelRaised))
                        .overlay(Capsule().strokeBorder(onPaper ? Color(.paperLine) : Color(.hairline), lineWidth: 1))
                }
        }
        .buttonStyle(PressableStyle())
    }
}
