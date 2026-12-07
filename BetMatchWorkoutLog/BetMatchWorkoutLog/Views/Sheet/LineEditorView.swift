import SwiftUI

struct LineEditorView: View {
    @StateObject private var viewModel: LineEditorViewModel
    @Environment(\.dismiss) private var dismiss

    init(line: SetLine, context: WorkoutSession, isNew: Bool, onSave: @escaping (SetLine) -> Void, onDelete: @escaping () -> Void) {
        _viewModel = StateObject(wrappedValue: LineEditorViewModel(line: line, context: context, isNew: isNew, onSave: onSave, onDelete: onDelete))
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetTopBar(eyebrow: viewModel.eyebrow, title: viewModel.title, onClose: viewModel.close)
            formScroll
        }
        .slip($viewModel.slip, text: $viewModel.slipText)
        .onChange(of: viewModel.shouldClose) { _, close in
            if close { dismiss() }
        }
    }

    private var formScroll: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                exerciseBlock
                numbersBlock
                feelBlock
                lastTimeBlock
                actionsBlock
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, 8)
            .padding(.bottom, Metrics.bottomRoom)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private var exerciseBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            FieldBox(title: "Exercise", prompt: "Bench Press", text: $viewModel.exercise)
            FlowLayout(spacing: 8) {
                ForEach(viewModel.suggestions, id: \.self) { title in
                    SuggestionChip(title: title) { viewModel.pick(title) }
                }
            }
        }
    }

    private var numbersBlock: some View {
        HStack(spacing: 12) {
            FieldBox(title: "Weight", prompt: "0", text: $viewModel.weight, keyboard: .decimalPad, suffix: viewModel.unitTitle)
            FieldBox(title: "Reps", prompt: "0", text: $viewModel.reps, keyboard: .numberPad, suffix: "reps")
        }
    }

    private var feelBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("How it felt")
                .font(AppFont.label(11))
                .tracking(1.2)
                .textCase(.uppercase)
                .foregroundStyle(Color(.mist))
            HStack(spacing: 10) {
                ForEach(viewModel.feelOptions) { feel in
                    StampChip(title: feel.title, isOn: viewModel.feel == feel) { viewModel.toggleFeel(feel) }
                }
            }
        }
    }

    private var lastTimeBlock: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(viewModel.lastTimeTitle)
                    .font(AppFont.title(17))
                    .foregroundStyle(Color(.paperInk))
                    .fixedSize(horizontal: false, vertical: true)
                Text(viewModel.todayCaption)
                    .font(AppFont.figure(14))
                    .foregroundStyle(Color(.emeraldDeep))
                    .fixedSize(horizontal: false, vertical: true)
                Text(viewModel.lastTimeCaption)
                    .font(AppFont.medium(13))
                    .foregroundStyle(Color(.paperInk).opacity(0.55))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            if viewModel.isUp {
                Image(.stampUp)
                    .resizable()
                    .frame(width: 52, height: 52)
                    .rotationEffect(.degrees(-14))
                    .transition(.scale(scale: 2).combined(with: .opacity))
            }
        }
        .padding(18)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color(.paper)))
        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: viewModel.isUp)
    }

    private var actionsBlock: some View {
        VStack(spacing: 12) {
            Button("Save line", action: viewModel.save)
                .buttonStyle(EmeraldButtonStyle())
                .disabled(!viewModel.canSave)
            if viewModel.canDelete {
                Button("Remove line", action: viewModel.requestDelete)
                    .buttonStyle(PanelButtonStyle(tint: Color(.berry)))
            }
        }
    }
}
