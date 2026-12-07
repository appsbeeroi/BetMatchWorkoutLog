import SwiftUI

struct PlacePickerView: View {
    @StateObject private var viewModel: PlacePickerViewModel
    @Environment(\.dismiss) private var dismiss

    init(date: Date, place: TrainingPlace, spot: String, onApply: @escaping (Date, TrainingPlace, String) -> Void) {
        _viewModel = StateObject(wrappedValue: PlacePickerViewModel(date: date, place: place, spot: spot, onApply: onApply))
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetTopBar(eyebrow: viewModel.dateCaption, title: "Date and place", onClose: viewModel.close)
            contentScroll
        }
        .onChange(of: viewModel.shouldClose) { _, close in
            if close { dismiss() }
        }
    }

    private var contentScroll: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                daysBlock
                placeBlock
                spotBlock
                Button("Apply to the sheet", action: viewModel.apply)
                    .buttonStyle(EmeraldButtonStyle())
            }
            .padding(.top, 8)
            .padding(.bottom, Metrics.bottomRoom)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private var daysBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("Day")
                .padding(.horizontal, Metrics.side)
            ScrollViewReader { proxy in
                ScrollView(.horizontal) {
                    HStack(spacing: 10) {
                        ForEach(viewModel.days) { chip in
                            dayChip(chip)
                                .id(chip.id)
                        }
                    }
                    .padding(.horizontal, Metrics.side)
                }
                .scrollIndicators(.hidden)
                .onAppear { proxy.scrollTo(viewModel.date, anchor: .trailing) }
            }
        }
    }

    private func dayChip(_ chip: PlacePickerViewModel.DayChip) -> some View {
        let isOn = viewModel.isSelected(chip)
        return Button {
            viewModel.selectDay(chip)
        } label: {
            VStack(spacing: 4) {
                Text(chip.weekday)
                    .font(AppFont.label(11))
                    .textCase(.uppercase)
                Text(chip.number)
                    .font(AppFont.display(22))
                Text(chip.month)
                    .font(AppFont.label(10))
            }
            .foregroundStyle(isOn ? Color(.midnight) : Color(.frost))
            .frame(width: 58, height: 84)
            .background {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(isOn ? AnyShapeStyle(LinearGradient.emeraldGlow) : AnyShapeStyle(Color(.midnight).opacity(0.5)))
                    .overlay {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(chip.isToday && !isOn ? Color(.gold) : Color(.hairline), lineWidth: 1)
                    }
            }
        }
        .buttonStyle(PressableStyle())
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: isOn)
    }

    private var placeBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("Where")
            StampSegment(options: viewModel.placeOptions, selected: viewModel.place, onSelect: viewModel.selectPlace)
        }
        .padding(.horizontal, Metrics.side)
    }

    private var spotBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            FieldBox(title: "Place name", prompt: "Iron Hall, garage, living room", text: $viewModel.spot)
            if !viewModel.spotSuggestions.isEmpty {
                FlowLayout(spacing: 8) {
                    ForEach(viewModel.spotSuggestions, id: \.self) { spot in
                        SuggestionChip(title: spot) { viewModel.pickSpot(spot) }
                    }
                }
            }
        }
        .padding(.horizontal, Metrics.side)
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(AppFont.label(11))
            .tracking(1.2)
            .textCase(.uppercase)
            .foregroundStyle(Color(.mist))
    }
}
