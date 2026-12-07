import SwiftUI

struct SheetView: View {
    @StateObject private var viewModel = SheetViewModel()

    var body: some View {
        VStack(spacing: 0) {
            headerBlock
            contentScroll
        }
        .overlay(alignment: .top) { toastLayer }
        .slip($viewModel.slip, text: $viewModel.slipText)
        .sheet(item: $viewModel.editingLine) { line in
            LineEditorView(
                line: line,
                context: viewModel.draftContext,
                isNew: false,
                onSave: viewModel.saveEdited,
                onDelete: { viewModel.deleteLine(line.id) }
            )
            .journalSheet()
        }
        .sheet(isPresented: $viewModel.isQuickLineOpen) {
            QuickLineView()
                .presentationDetents([.medium, .large])
                .journalSheet()
        }
        .sheet(isPresented: $viewModel.isPlatesOpen) {
            PlatesView()
                .journalSheet()
        }
        .sheet(isPresented: $viewModel.isPlaceOpen) {
            PlacePickerView(
                date: viewModel.draftDate,
                place: viewModel.draftPlace,
                spot: viewModel.draftSpot,
                onApply: viewModel.applyPlace
            )
            .journalSheet()
        }
    }

    private var headerBlock: some View {
        VStack(spacing: 0) {
            ScreenHeader(eyebrow: viewModel.eyebrow, title: viewModel.title) {
                HStack(spacing: 10) {
                    IconCircleButton(icon: .iconQuickLine, action: viewModel.openQuickLine)
                    IconCircleButton(icon: .iconPlates, action: viewModel.openPlates)
                }
            }
            placeStrip
        }
    }

    private var placeStrip: some View {
        Button(action: viewModel.openPlace) {
            HStack(spacing: 12) {
                Text(viewModel.placeTitle)
                    .font(AppFont.label(12))
                    .tracking(1.1)
                    .textCase(.uppercase)
                    .foregroundStyle(Color(.midnight))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color(.emerald)))
                Text(viewModel.spotTitle)
                    .font(AppFont.strong(15))
                    .foregroundStyle(Color(.frost).opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Text(viewModel.unitTitle)
                    .font(AppFont.figure(13))
                    .foregroundStyle(Color(.gold))
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Color(.mist))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background {
                Capsule()
                    .fill(Color(.midnight).opacity(0.5))
                    .overlay(Capsule().strokeBorder(Color(.hairline), lineWidth: 1))
            }
        }
        .buttonStyle(PressableStyle())
        .padding(.horizontal, Metrics.side)
        .padding(.bottom, 14)
    }

    private var contentScroll: some View {
        ScrollView {
            VStack(spacing: 20) {
                paperBlock
                patternBlock
                actionsBlock
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, 14)
            .padding(.bottom, Metrics.bottomRoom)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private var paperBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            paperHeading
            if viewModel.isEmpty {
                emptyPaper
            } else {
                rowsBlock
            }
            newLineBlock
        }
        .background(paperSurface)
        .overlay(alignment: .top) {
            SpiralBinding()
                .offset(y: -12)
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: viewModel.rows.map(\.id))
    }

    private var paperSurface: some View {
        RoundedRectangle(cornerRadius: 26, style: .continuous)
            .fill(Color(.paper))
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(Color(.berry).opacity(0.4))
                    .frame(width: 1.2)
                    .padding(.leading, 54)
            }
            .shadow(color: .black.opacity(0.3), radius: 20, y: 12)
    }

    private var paperHeading: some View {
        HStack {
            Text(viewModel.lineCountCaption)
                .font(AppFont.label(11))
                .tracking(1.3)
                .textCase(.uppercase)
                .foregroundStyle(Color(.berry))
            Spacer()
            Text(viewModel.unitTitle)
                .font(AppFont.figure(12))
                .foregroundStyle(Color(.paperInk).opacity(0.4))
        }
        .padding(.leading, 66)
        .padding(.trailing, 18)
        .padding(.top, 26)
        .padding(.bottom, 6)
    }

    private var emptyPaper: some View {
        HStack(spacing: 14) {
            Image(.emptySheet)
                .resizable()
                .scaledToFit()
                .frame(width: 92, height: 92)
            VStack(alignment: .leading, spacing: 6) {
                Text("A clean page")
                    .font(AppFont.title(17))
                    .foregroundStyle(Color(.paperInk))
                Text("Write the first set below. One line is one set.")
                    .font(AppFont.medium(14))
                    .foregroundStyle(Color(.paperInk).opacity(0.6))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.leading, 62)
        .padding(.trailing, 16)
        .padding(.vertical, 10)
    }

    private var rowsBlock: some View {
        VStack(spacing: 0) {
            ForEach(viewModel.rows) { row in
                lineRow(row)
                    .transition(.asymmetric(insertion: .move(edge: .top).combined(with: .opacity), removal: .opacity))
            }
        }
    }

    private func lineRow(_ row: SheetViewModel.Row) -> some View {
        Button {
            viewModel.edit(row.id)
        } label: {
            VStack(spacing: 0) {
                HStack(alignment: .top, spacing: 0) {
                    Text(row.number)
                        .font(AppFont.figure(13))
                        .foregroundStyle(Color(.paperInk).opacity(0.35))
                        .frame(width: 54)
                        .padding(.top, 3)
                    lineText(row)
                        .padding(.leading, 12)
                    Spacer(minLength: 8)
                    if row.isUp {
                        Image(.stampUp)
                            .resizable()
                            .frame(width: 42, height: 42)
                            .rotationEffect(.degrees(-12))
                            .transition(.scale(scale: 2.2).combined(with: .opacity))
                    }
                }
                .padding(.vertical, 14)
                .padding(.trailing, 14)
                Rectangle()
                    .fill(Color(.paperLine))
                    .frame(height: 1)
                    .padding(.leading, 54)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
    }

    private func lineText(_ row: SheetViewModel.Row) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(row.exercise)
                .font(AppFont.strong(17))
                .foregroundStyle(Color(.paperInk))
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                Text(row.figures)
                    .font(AppFont.figure(16))
                    .foregroundStyle(Color(.emeraldDeep))
                if let feel = row.feel {
                    Text(feel)
                        .font(AppFont.label(10))
                        .tracking(1)
                        .textCase(.uppercase)
                        .foregroundStyle(Color(.paperInk).opacity(0.6))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color(.paperLine).opacity(0.7)))
                }
            }
            Text(row.lastTime)
                .font(AppFont.medium(13))
                .foregroundStyle(Color(.paperInk).opacity(0.5))
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var newLineBlock: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 0) {
                Text("+")
                    .font(AppFont.display(20))
                    .foregroundStyle(Color(.emeraldDeep))
                    .frame(width: 54)
                PaperField(prompt: "Exercise", text: $viewModel.exerciseInput)
                    .padding(.leading, 12)
            }
            numbersRow
            if let hint = viewModel.inputHint {
                Text(hint)
                    .font(AppFont.medium(13))
                    .foregroundStyle(Color(.emeraldDeep))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, 66)
            }
            FlowLayout(spacing: 8) {
                ForEach(viewModel.suggestions, id: \.self) { title in
                    SuggestionChip(title: title, onPaper: true) { viewModel.pick(title) }
                }
            }
            .padding(.leading, 66)
        }
        .padding(.top, 18)
        .padding(.bottom, 22)
        .padding(.trailing, 16)
    }

    private var numbersRow: some View {
        HStack(alignment: .bottom, spacing: 10) {
            PaperField(prompt: "0", text: $viewModel.weightInput, keyboard: .decimalPad, font: AppFont.figure(18), suffix: viewModel.unitTitle)
                .frame(width: 92)
            Text("×")
                .font(AppFont.title(18))
                .foregroundStyle(Color(.paperInk).opacity(0.4))
                .padding(.bottom, 6)
            PaperField(prompt: "0", text: $viewModel.repsInput, keyboard: .numberPad, font: AppFont.figure(18), suffix: "reps")
                .frame(width: 92)
            Spacer(minLength: 0)
            addButton
        }
        .padding(.leading, 66)
    }

    private var addButton: some View {
        Button(action: viewModel.addLine) {
            Image(systemName: "plus")
                .font(.system(size: 20, weight: .heavy))
                .foregroundStyle(Color(.paper))
                .frame(width: 50, height: 50)
                .background(Circle().fill(Color(.paperInk)))
                .overlay(Circle().strokeBorder(Color(.emerald), lineWidth: 2).padding(3))
        }
        .buttonStyle(PressableStyle())
        .opacity(viewModel.canAddLine ? 1 : 0.35)
        .disabled(!viewModel.canAddLine)
    }

    @ViewBuilder
    private var patternBlock: some View {
        if let title = viewModel.patternTitle {
            Button(action: viewModel.layDownPattern) {
                HStack(spacing: 14) {
                    Image(.iconStamp)
                        .renderingMode(.template)
                        .resizable()
                        .frame(width: 28, height: 28)
                        .foregroundStyle(Color(.gold))
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Lay down \(title)")
                            .font(AppFont.title(16))
                            .foregroundStyle(Color(.frost))
                            .fixedSize(horizontal: false, vertical: true)
                        Text(viewModel.patternCaption)
                            .font(AppFont.medium(13))
                            .foregroundStyle(Color(.mist))
                    }
                    Spacer(minLength: 8)
                    Image(systemName: "arrow.down")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color(.gold))
                }
                .padding(16)
                .background {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(Color(.panel).opacity(0.8))
                        .overlay {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .strokeBorder(Color(.gold).opacity(0.6), style: StrokeStyle(lineWidth: 1.2, dash: [5, 4]))
                        }
                }
            }
            .buttonStyle(PressableStyle())
        }
    }

    private var actionsBlock: some View {
        HStack(spacing: 12) {
            Button("Clear", action: viewModel.requestClear)
                .buttonStyle(PanelButtonStyle(tint: Color(.mist)))
                .frame(width: 112)
                .disabled(viewModel.isEmpty)
            Button("Save sheet", action: viewModel.requestSave)
                .buttonStyle(EmeraldButtonStyle())
        }
    }

    private var toastLayer: some View {
        ZStack {
            if let toast = viewModel.toast {
                ToastBanner(text: toast)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .padding(.top, 6)
        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: viewModel.toast)
    }
}
