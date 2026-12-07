import SwiftUI

struct NameCardView: View {
    @StateObject private var viewModel: NameCardViewModel
    @Environment(\.dismiss) private var dismiss

    init(nameID: UUID) {
        _viewModel = StateObject(wrappedValue: NameCardViewModel(nameID: nameID))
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
        .sheet(isPresented: $viewModel.isMergeOpen) {
            mergeSheet
                .presentationDetents([.medium, .large])
                .journalSheet()
        }
    }

    private var contentScroll: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                lastTimeCard
                Button("Write it on today's sheet", action: viewModel.writeToday)
                    .buttonStyle(EmeraldButtonStyle())
                historyBlock
                manageBlock
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, 6)
            .padding(.bottom, Metrics.bottomRoom)
        }
        .scrollIndicators(.hidden)
    }

    private var lastTimeCard: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                Text(viewModel.lastCaption)
                    .font(AppFont.label(11))
                    .tracking(1)
                    .textCase(.uppercase)
                    .foregroundStyle(Color(.paperInk).opacity(0.5))
                    .fixedSize(horizontal: false, vertical: true)
                Text(viewModel.lastFigures)
                    .font(AppFont.display(30))
                    .foregroundStyle(Color(.paperInk))
                    .fixedSize(horizontal: false, vertical: true)
                Text(viewModel.countCaption)
                    .font(AppFont.medium(14))
                    .foregroundStyle(Color(.paperInk).opacity(0.6))
                if let best = viewModel.bestCaption {
                    Text(best)
                        .font(AppFont.strong(14))
                        .foregroundStyle(Color(.emeraldDeep))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
            Image(.iconPlates)
                .renderingMode(.template)
                .resizable()
                .frame(width: 40, height: 40)
                .foregroundStyle(Color(.paperLine))
                .rotationEffect(.degrees(-10))
        }
        .padding(20)
        .background {
            RoundedRectangle(cornerRadius: Metrics.card, style: .continuous)
                .fill(Color(.paper))
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(Color(.emerald))
                        .frame(height: 5)
                }
                .clipShape(RoundedRectangle(cornerRadius: Metrics.card, style: .continuous))
        }
    }

    @ViewBuilder
    private var historyBlock: some View {
        if viewModel.hasHistory {
            VStack(alignment: .leading, spacing: 10) {
                Text("History")
                    .font(AppFont.label(11))
                    .tracking(1.2)
                    .textCase(.uppercase)
                    .foregroundStyle(Color(.mist))
                VStack(spacing: 0) {
                    ForEach(viewModel.history) { row in
                        historyRow(row)
                    }
                }
                .padding(.horizontal, 16)
                .background {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(Color(.panel).opacity(0.85))
                        .overlay {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .strokeBorder(LinearGradient.rim, lineWidth: 1)
                        }
                }
            }
        }
    }

    private func historyRow(_ row: NameCardViewModel.HistoryRow) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(row.isUp ? Color(.emerald) : Color(.hairline))
                .frame(width: 8, height: 8)
            Text(row.day)
                .font(AppFont.strong(14))
                .foregroundStyle(Color(.mist))
                .frame(width: 64, alignment: .leading)
            Text(row.figures)
                .font(AppFont.figure(15))
                .foregroundStyle(Color(.frost))
            Spacer(minLength: 4)
            if row.isUp {
                Image(.stampUp)
                    .resizable()
                    .frame(width: 26, height: 26)
            }
        }
        .padding(.vertical, 11)
    }

    private var manageBlock: some View {
        VStack(spacing: 10) {
            Button("Rename", action: viewModel.requestRename)
                .buttonStyle(PanelButtonStyle(tint: Color(.frost)))
            Button("Merge into another name", action: viewModel.openMerge)
                .buttonStyle(PanelButtonStyle(tint: Color(.gold)))
            Button(viewModel.hideTitle, action: viewModel.toggleHidden)
                .buttonStyle(PanelButtonStyle(tint: Color(.mist)))
            if viewModel.canDelete {
                Button("Delete name", action: viewModel.requestDelete)
                    .buttonStyle(PanelButtonStyle(tint: Color(.berry)))
            }
        }
    }

    private var mergeSheet: some View {
        VStack(spacing: 0) {
            SheetTopBar(eyebrow: "Merge \(viewModel.title)", title: "Into which name") {
                viewModel.isMergeOpen = false
            }
            ScrollView {
                FlowLayout(spacing: 10) {
                    ForEach(viewModel.mergeTargets) { target in
                        SuggestionChip(title: target.title, onPaper: false) {
                            viewModel.requestMerge(into: target)
                        }
                    }
                }
                .padding(.horizontal, Metrics.side)
                .padding(.top, 8)
                .padding(.bottom, Metrics.bottomRoom)
            }
            .scrollIndicators(.hidden)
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
