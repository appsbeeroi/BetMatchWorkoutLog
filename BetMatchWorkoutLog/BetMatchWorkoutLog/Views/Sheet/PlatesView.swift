import SwiftUI

struct PlatesView: View {
    @StateObject private var viewModel = PlatesViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetTopBar(eyebrow: "Plates", title: "Load the bar") { dismiss() }
            contentScroll
        }
    }

    private var contentScroll: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                targetBlock
                barbellBlock
                summaryBlock
                barBlock
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, 8)
            .padding(.bottom, Metrics.bottomRoom)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private var targetBlock: some View {
        HStack(alignment: .bottom, spacing: 12) {
            FieldBox(title: "Total weight", prompt: "0", text: $viewModel.targetInput, keyboard: .decimalPad, suffix: viewModel.unitTitle)
            SymbolCircleButton(systemName: "minus", size: 50) { viewModel.nudge(-1) }
            SymbolCircleButton(systemName: "plus", size: 50) { viewModel.nudge(1) }
        }
    }

    private var barbellBlock: some View {
        HStack(spacing: 0) {
            sleeve
            Spacer(minLength: 0)
            Capsule()
                .fill(LinearGradient(colors: [Color(.frost), Color(.mist)], startPoint: .top, endPoint: .bottom))
                .frame(width: 70, height: 8)
            Spacer(minLength: 0)
            sleeve
                .scaleEffect(x: -1, y: 1)
        }
        .frame(height: 170)
        .padding(.horizontal, 6)
        .background {
            RoundedRectangle(cornerRadius: Metrics.card, style: .continuous)
                .fill(Color(.midnight).opacity(0.45))
                .overlay {
                    RoundedRectangle(cornerRadius: Metrics.card, style: .continuous)
                        .strokeBorder(Color(.hairline), lineWidth: 1)
                }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.7), value: viewModel.plates.map(\.label))
    }

    private var sleeve: some View {
        HStack(spacing: 3) {
            Capsule()
                .fill(Color(.mist))
                .frame(width: 18, height: 10)
            ForEach(viewModel.plates.reversed()) { plate in
                plateView(plate)
                    .transition(.move(edge: .leading).combined(with: .opacity))
            }
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(Color(.frost))
                .frame(width: 7, height: 34)
        }
    }

    private func plateView(_ plate: PlatesViewModel.Plate) -> some View {
        RoundedRectangle(cornerRadius: 5, style: .continuous)
            .fill(fill(for: plate.tone))
            .overlay {
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.35), lineWidth: 1)
            }
            .frame(width: 13, height: 140 * plate.height)
    }

    private func fill(for tone: PlatesViewModel.Tone) -> LinearGradient {
        switch tone {
        case .emerald:
            LinearGradient.emeraldGlow
        case .gold:
            LinearGradient(colors: [Color(.gold), Color(.gold).opacity(0.7)], startPoint: .top, endPoint: .bottom)
        case .frost:
            LinearGradient(colors: [Color(.frost), Color(.mist)], startPoint: .top, endPoint: .bottom)
        }
    }

    private var summaryBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(viewModel.headline)
                .font(AppFont.display(24))
                .foregroundStyle(Color(.frost))
                .fixedSize(horizontal: false, vertical: true)
            if !viewModel.sideList.isEmpty {
                Text(viewModel.sideList)
                    .font(AppFont.figure(18))
                    .foregroundStyle(Color(.emerald))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(viewModel.loadedCaption)
                .font(AppFont.medium(14))
                .foregroundStyle(Color(.mist))
                .fixedSize(horizontal: false, vertical: true)
            if !viewModel.remainderCaption.isEmpty {
                Text(viewModel.remainderCaption)
                    .font(AppFont.strong(14))
                    .foregroundStyle(Color(.gold))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var barBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Bar weight")
                .font(AppFont.label(11))
                .tracking(1.2)
                .textCase(.uppercase)
                .foregroundStyle(Color(.mist))
            FlowLayout(spacing: 8) {
                ForEach(viewModel.barOptions, id: \.value) { option in
                    StampChip(title: option.title, isOn: option.value == viewModel.barWeight) {
                        viewModel.selectBar(option.value)
                    }
                }
            }
        }
    }
}
