import SwiftUI

struct PaperField: View {
    let prompt: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default
    var font: Font = AppFont.strong(17)
    var suffix: String?

    var body: some View {
        VStack(spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                TextField("", text: $text, prompt: Text(prompt).foregroundStyle(Color(.paperInk).opacity(0.32)))
                    .font(font)
                    .foregroundStyle(Color(.paperInk))
                    .tint(Color(.emeraldDeep))
                    .keyboardType(keyboard)
                    .autocorrectionDisabled()
                if let suffix {
                    Text(suffix)
                        .font(AppFont.figure(13))
                        .foregroundStyle(Color(.paperInk).opacity(0.45))
                }
            }
            Rectangle()
                .fill(Color(.paperInk).opacity(0.18))
                .frame(height: 1.2)
        }
    }
}
