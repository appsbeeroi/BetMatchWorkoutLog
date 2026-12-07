import SwiftUI

struct DatesView: View {
    @StateObject private var viewModel = DatesViewModel()

    var body: some View {
        VStack(spacing: 0) {
            headerBlock
            listScroll
        }
        .sheet(item: $viewModel.openedSession) { token in
            SessionDetailView(sessionID: token.id)
                .journalSheet()
        }
    }

    private var headerBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            ScreenHeader(eyebrow: viewModel.eyebrow, title: "Dates")
            searchField
            filterRow
        }
        .padding(.bottom, 12)
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color(.mist))
            TextField("", text: $viewModel.query, prompt: Text("Find an exercise or place").foregroundStyle(Color(.mist).opacity(0.6)))
                .font(AppFont.strong(16))
                .foregroundStyle(Color(.frost))
                .tint(Color(.emerald))
                .autocorrectionDisabled()
            if !viewModel.query.isEmpty {
                Button(action: viewModel.clearQuery) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color(.mist))
                }
                .buttonStyle(PressableStyle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .background {
            Capsule()
                .fill(Color(.midnight).opacity(0.55))
                .overlay(Capsule().strokeBorder(Color(.hairline), lineWidth: 1))
        }
        .padding(.horizontal, Metrics.side)
    }

    private var filterRow: some View {
        HStack(spacing: 10) {
            ForEach(viewModel.filters) { filter in
                StampChip(title: filter.title, isOn: viewModel.filter == filter) { viewModel.select(filter) }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Metrics.side)
    }

    private var listScroll: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 14) {
                Text(viewModel.resultCaption)
                    .font(AppFont.medium(13))
                    .foregroundStyle(Color(.mist))
                    .fixedSize(horizontal: false, vertical: true)
                if viewModel.tickets.isEmpty {
                    EmptyStateView(image: .emptyDates, title: viewModel.emptyTitle, message: viewModel.emptyMessage)
                } else {
                    ForEach(viewModel.tickets) { ticket in
                        ticketCard(ticket)
                    }
                }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, 4)
            .padding(.bottom, Metrics.bottomRoom)
            .animation(.spring(response: 0.45, dampingFraction: 0.82), value: viewModel.tickets.map(\.id))
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private func ticketCard(_ ticket: DatesViewModel.Ticket) -> some View {
        Button {
            viewModel.open(ticket.id)
        } label: {
            HStack(spacing: 0) {
                stub(ticket)
                perforation
                ticketBody(ticket)
            }
            .background(Color(.panel))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(ticketRim)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
    }

    private func stub(_ ticket: DatesViewModel.Ticket) -> some View {
        VStack(spacing: 2) {
            Text(ticket.weekday)
                .font(AppFont.label(11))
                .textCase(.uppercase)
                .foregroundStyle(Color(.midnight).opacity(0.7))
            Text(ticket.day)
                .font(AppFont.display(30))
                .foregroundStyle(Color(.midnight))
            Text(ticket.month)
                .font(AppFont.label(11))
                .tracking(1.2)
                .foregroundStyle(Color(.midnight).opacity(0.7))
        }
        .frame(width: 78)
        .frame(maxHeight: .infinity)
        .background(ticket.isPattern ? AnyShapeStyle(Color(.gold)) : AnyShapeStyle(LinearGradient.emeraldGlow))
    }

    private var perforation: some View {
        VStack(spacing: 5) {
            ForEach(0..<14, id: \.self) { _ in
                Circle()
                    .fill(Color(.navy))
                    .frame(width: 4, height: 4)
            }
        }
        .frame(width: 10)
        .frame(maxHeight: .infinity)
        .clipped()
        .background(Color(.panel))
    }

    private func ticketBody(_ ticket: DatesViewModel.Ticket) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Text(ticket.place)
                    .font(AppFont.label(11))
                    .tracking(1.2)
                    .textCase(.uppercase)
                    .foregroundStyle(Color(.emerald))
                if !ticket.spot.isEmpty {
                    Text(ticket.spot)
                        .font(AppFont.strong(13))
                        .foregroundStyle(Color(.mist))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                badges(ticket)
            }
            ForEach(ticket.preview, id: \.self) { line in
                Text(line)
                    .font(AppFont.strong(15))
                    .foregroundStyle(Color(.frost))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let more = ticket.more {
                Text(more)
                    .font(AppFont.medium(13))
                    .foregroundStyle(Color(.mist))
            }
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func badges(_ ticket: DatesViewModel.Ticket) -> some View {
        if ticket.isPattern {
            Image(.iconStamp)
                .renderingMode(.template)
                .resizable()
                .frame(width: 18, height: 18)
                .foregroundStyle(Color(.gold))
        }
    }

    private var ticketRim: some View {
        RoundedRectangle(cornerRadius: 22, style: .continuous)
            .strokeBorder(LinearGradient.rim, lineWidth: 1)
    }
}
