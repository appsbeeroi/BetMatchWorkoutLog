import SwiftUI

struct AimView: View {
    @ObservedObject var viewModel: WeekViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetTopBar(eyebrow: "Week", title: "Aim and focus") { dismiss() }
            contentScroll
        }
    }

    private var contentScroll: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                aimBlock
                watchBlock
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, 8)
            .padding(.bottom, Metrics.bottomRoom)
        }
        .scrollIndicators(.hidden)
    }

    private var aimBlock: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Workouts per week")
                .font(AppFont.label(11))
                .tracking(1.2)
                .textCase(.uppercase)
                .foregroundStyle(Color(.mist))
            CounterStepper(
                value: viewModel.aimValue,
                caption: "Aim",
                onMinus: { viewModel.changeAim(by: -1) },
                onPlus: { viewModel.changeAim(by: 1) }
            )
            .padding(16)
            .background {
                RoundedRectangle(cornerRadius: Metrics.card, style: .continuous)
                    .fill(Color(.midnight).opacity(0.5))
                    .overlay {
                        RoundedRectangle(cornerRadius: Metrics.card, style: .continuous)
                            .strokeBorder(Color(.hairline), lineWidth: 1)
                    }
            }
        }
    }

    private var watchBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Exercise to watch")
                .font(AppFont.label(11))
                .tracking(1.2)
                .textCase(.uppercase)
                .foregroundStyle(Color(.mist))
            Text("Tap one to follow its lines through the week. Tap it again to stop.")
                .font(AppFont.medium(14))
                .foregroundStyle(Color(.mist))
                .fixedSize(horizontal: false, vertical: true)
            FlowLayout(spacing: 10) {
                ForEach(viewModel.watchCandidates, id: \.self) { title in
                    StampChip(title: title, isOn: viewModel.isWatched(title)) { viewModel.watch(title) }
                }
            }
        }
    }
}
