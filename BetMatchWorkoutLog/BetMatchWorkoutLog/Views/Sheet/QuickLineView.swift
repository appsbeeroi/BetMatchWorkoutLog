import SwiftUI

struct QuickLineView: View {
    @StateObject private var viewModel = QuickLineViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetTopBar(eyebrow: "Quick line", title: "Scribble a set", onClose: viewModel.close)
            contentScroll
        }
        .slip($viewModel.slip, text: $viewModel.slipText)
        .onChange(of: viewModel.shouldClose) { _, close in
            if close { dismiss() }
        }
    }

    private var contentScroll: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                inputBlock
                previewBlock
                examplesBlock
                actionsBlock
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, 8)
            .padding(.bottom, Metrics.bottomRoom)
        }
        .scrollIndicators(.hidden)
    }

    private var inputBlock: some View {
        FieldBox(title: "One line", prompt: "Bench Press 60x8", text: $viewModel.text)
            .onSubmit { viewModel.submit(andClose: false) }
            .submitLabel(.next)
    }

    private var previewBlock: some View {
        HStack(spacing: 14) {
            Image(.iconQuickLine)
                .renderingMode(.template)
                .resizable()
                .frame(width: 26, height: 26)
                .foregroundStyle(viewModel.isReadable ? Color(.emerald) : Color(.mist))
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.previewTitle)
                    .font(AppFont.title(17))
                    .foregroundStyle(Color(.frost))
                    .fixedSize(horizontal: false, vertical: true)
                Text(viewModel.previewCaption)
                    .font(AppFont.figure(14))
                    .foregroundStyle(viewModel.isReadable ? Color(.emerald) : Color(.mist))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(.midnight).opacity(0.5))
                .overlay {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(viewModel.isReadable ? Color(.emerald).opacity(0.6) : Color(.hairline), lineWidth: 1)
                }
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.isReadable)
    }

    private var examplesBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Try one")
                .font(AppFont.label(11))
                .tracking(1.2)
                .textCase(.uppercase)
                .foregroundStyle(Color(.mist))
            FlowLayout(spacing: 8) {
                ForEach(viewModel.examples, id: \.self) { example in
                    SuggestionChip(title: example) { viewModel.useExample(example) }
                }
            }
        }
    }

    private var actionsBlock: some View {
        VStack(spacing: 12) {
            if !viewModel.addedCaption.isEmpty {
                Text(viewModel.addedCaption)
                    .font(AppFont.strong(14))
                    .foregroundStyle(Color(.emerald))
                    .frame(maxWidth: .infinity)
            }
            Button("Add and close") { viewModel.submit(andClose: true) }
                .buttonStyle(EmeraldButtonStyle())
                .disabled(!viewModel.canSubmit)
            Button("Add and write another") { viewModel.submit(andClose: false) }
                .buttonStyle(PanelButtonStyle())
                .disabled(!viewModel.canSubmit)
        }
    }
}
