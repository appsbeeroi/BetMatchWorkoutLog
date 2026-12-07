import SwiftUI

struct SessionDetailView: View {
    @StateObject private var viewModel: SessionDetailViewModel
    @Environment(\.dismiss) private var dismiss

    init(sessionID: UUID) {
        _viewModel = StateObject(wrappedValue: SessionDetailViewModel(sessionID: sessionID))
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetTopBar(eyebrow: viewModel.eyebrow, title: viewModel.title, onClose: viewModel.close)
            if viewModel.exists {
                contentScroll
            } else {
                Spacer()
            }
        }
        .overlay(alignment: .top) { toastLayer }
        .slip($viewModel.slip, text: $viewModel.slipText)
        .onChange(of: viewModel.shouldClose) { _, close in
            if close { dismiss() }
        }
        .sheet(item: $viewModel.editingLine) { line in
            if let session = viewModel.session {
                LineEditorView(
                    line: line,
                    context: session,
                    isNew: false,
                    onSave: viewModel.save,
                    onDelete: { viewModel.deleteLine(line.id) }
                )
                .journalSheet()
            }
        }
        .sheet(item: $viewModel.newLine) { line in
            if let session = viewModel.session {
                LineEditorView(line: line, context: session, isNew: true, onSave: viewModel.save, onDelete: {})
                    .journalSheet()
            }
        }
        .sheet(isPresented: $viewModel.isPlaceOpen) {
            if let session = viewModel.session {
                PlacePickerView(date: session.date, place: session.place, spot: session.spot, onApply: viewModel.applyPlace)
                    .journalSheet()
            }
        }
    }

    private var contentScroll: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                summaryRow
                linesCard
                noteBlock
                actionsBlock
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, 6)
            .padding(.bottom, Metrics.bottomRoom)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private var summaryRow: some View {
        HStack(spacing: 10) {
            Text(viewModel.summary)
                .font(AppFont.strong(14))
                .foregroundStyle(Color(.mist))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            if viewModel.isPattern {
                Label {
                    Text("Pattern")
                } icon: {
                    Image(.iconStamp)
                        .renderingMode(.template)
                        .resizable()
                        .frame(width: 14, height: 14)
                }
                .font(AppFont.label(11))
                .textCase(.uppercase)
                .foregroundStyle(Color(.gold))
            }
            Button(action: viewModel.openPlace) {
                Text("Date and place")
                    .font(AppFont.strong(13))
                    .foregroundStyle(Color(.emerald))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Capsule().strokeBorder(Color(.emerald).opacity(0.6), lineWidth: 1))
            }
            .buttonStyle(PressableStyle())
        }
    }

    private var linesCard: some View {
        VStack(spacing: 0) {
            ForEach(viewModel.rows) { row in
                lineRow(row)
            }
            addLineButton
        }
        .padding(.top, 10)
        .background {
            RoundedRectangle(cornerRadius: Metrics.card, style: .continuous)
                .fill(Color(.paper))
                .overlay(alignment: .leading) {
                    Rectangle()
                        .fill(Color(.berry).opacity(0.4))
                        .frame(width: 1.2)
                        .padding(.leading, 50)
                }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.rows.map(\.id))
    }

    private func lineRow(_ row: SessionDetailViewModel.Row) -> some View {
        Button {
            viewModel.edit(row.id)
        } label: {
            VStack(spacing: 0) {
                HStack(alignment: .top, spacing: 0) {
                    Text(row.number)
                        .font(AppFont.figure(13))
                        .foregroundStyle(Color(.paperInk).opacity(0.35))
                        .frame(width: 50)
                        .padding(.top, 3)
                    VStack(alignment: .leading, spacing: 5) {
                        Text(row.exercise)
                            .font(AppFont.strong(17))
                            .foregroundStyle(Color(.paperInk))
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        HStack(spacing: 8) {
                            Text(row.figures)
                                .font(AppFont.figure(15))
                                .foregroundStyle(Color(.emeraldDeep))
                            if let feel = row.feel {
                                Text(feel)
                                    .font(AppFont.label(10))
                                    .textCase(.uppercase)
                                    .foregroundStyle(Color(.paperInk).opacity(0.55))
                            }
                        }
                        Text(row.lastTime)
                            .font(AppFont.medium(13))
                            .foregroundStyle(Color(.paperInk).opacity(0.5))
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.leading, 12)
                    Spacer(minLength: 8)
                    if row.isUp {
                        Image(.stampUp)
                            .resizable()
                            .frame(width: 38, height: 38)
                            .rotationEffect(.degrees(-12))
                    }
                }
                .padding(.vertical, 13)
                .padding(.trailing, 14)
                Rectangle()
                    .fill(Color(.paperLine))
                    .frame(height: 1)
                    .padding(.leading, 50)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
    }

    private var addLineButton: some View {
        Button(action: viewModel.startNewLine) {
            HStack(spacing: 0) {
                Text("+")
                    .font(AppFont.display(20))
                    .foregroundStyle(Color(.emeraldDeep))
                    .frame(width: 50)
                Text("Add a line to this date")
                    .font(AppFont.strong(15))
                    .foregroundStyle(Color(.emeraldDeep))
                    .padding(.leading, 12)
                Spacer()
            }
            .padding(.vertical, 18)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
    }

    private var noteBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Note")
                .font(AppFont.label(11))
                .tracking(1.2)
                .textCase(.uppercase)
                .foregroundStyle(Color(.mist))
            TextField("", text: $viewModel.noteInput, prompt: Text("How the session went").foregroundStyle(Color(.mist).opacity(0.6)), axis: .vertical)
                .font(AppFont.medium(16))
                .foregroundStyle(Color(.frost))
                .tint(Color(.emerald))
                .onSubmit(viewModel.commitNote)
                .padding(16)
                .background {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color(.midnight).opacity(0.5))
                        .overlay {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .strokeBorder(Color(.hairline), lineWidth: 1)
                        }
                }
        }
        .onDisappear(perform: viewModel.commitNote)
    }

    private var actionsBlock: some View {
        VStack(spacing: 12) {
            Button("Copy lines to the open sheet", action: viewModel.copyToToday)
                .buttonStyle(EmeraldButtonStyle())
            Button(action: viewModel.togglePattern) {
                HStack(spacing: 8) {
                    Image(.iconStamp)
                        .renderingMode(.template)
                        .resizable()
                        .frame(width: 18, height: 18)
                    Text(viewModel.patternTitle)
                }
            }
            .buttonStyle(PanelButtonStyle(tint: Color(.gold)))
            Button("Tear out this sheet", action: viewModel.requestDelete)
                .buttonStyle(PanelButtonStyle(tint: Color(.berry)))
        }
    }

    private var toastLayer: some View {
        ZStack {
            if let toast = viewModel.toast {
                ToastBanner(text: toast)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .padding(.top, 70)
        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: viewModel.toast)
    }
}
