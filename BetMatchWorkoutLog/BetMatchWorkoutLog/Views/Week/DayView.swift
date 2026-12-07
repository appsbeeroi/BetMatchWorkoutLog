import SwiftUI

struct DayView: View {
    @StateObject private var viewModel: DayViewModel
    @Environment(\.dismiss) private var dismiss

    init(date: Date) {
        _viewModel = StateObject(wrappedValue: DayViewModel(date: date))
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetTopBar(eyebrow: viewModel.eyebrow, title: viewModel.title, onClose: viewModel.close)
            contentScroll
        }
        .slip($viewModel.slip, text: $viewModel.slipText)
        .onChange(of: viewModel.shouldClose) { _, close in
            if close { dismiss() }
        }
        .sheet(item: $viewModel.openedSession) { token in
            SessionDetailView(sessionID: token.id)
                .journalSheet()
        }
    }

    private var contentScroll: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if viewModel.isEmpty {
                    Text(viewModel.emptyMessage)
                        .font(AppFont.medium(15))
                        .foregroundStyle(Color(.mist))
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    ForEach(viewModel.cards) { card in
                        sessionCard(card)
                    }
                }
                Button(viewModel.startTitle, action: viewModel.startSheet)
                    .buttonStyle(EmeraldButtonStyle())
                    .padding(.top, 6)
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, 6)
            .padding(.bottom, Metrics.bottomRoom)
        }
        .scrollIndicators(.hidden)
    }

    private func sessionCard(_ card: DayViewModel.Card) -> some View {
        Button {
            viewModel.open(card.id)
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Text(card.place)
                        .font(AppFont.label(11))
                        .tracking(1.2)
                        .textCase(.uppercase)
                        .foregroundStyle(Color(.emeraldDeep))
                    if !card.spot.isEmpty {
                        Text(card.spot)
                            .font(AppFont.strong(13))
                            .foregroundStyle(Color(.paperInk).opacity(0.6))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer()
                    if card.isPattern {
                        Image(.iconStamp)
                            .renderingMode(.template)
                            .resizable()
                            .frame(width: 18, height: 18)
                            .foregroundStyle(Color(.gold))
                    }
                }
                ForEach(Array(card.lines.enumerated()), id: \.offset) { _, line in
                    Text(line)
                        .font(AppFont.strong(15))
                        .foregroundStyle(Color(.paperInk))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color(.paper)))
        }
        .buttonStyle(PressableStyle())
    }
}
