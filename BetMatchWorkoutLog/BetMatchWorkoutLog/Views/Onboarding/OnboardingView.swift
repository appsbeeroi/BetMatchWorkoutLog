import SwiftUI

struct OnboardingView: View {
    @StateObject private var viewModel: OnboardingViewModel

    init(onFinish: @escaping () -> Void) {
        _viewModel = StateObject(wrappedValue: OnboardingViewModel(onFinish: onFinish))
    }

    var body: some View {
        ZStack {
            backgroundLayer
            VStack(spacing: 0) {
                headerBlock
                pageScroll
                footerBlock
            }
        }
    }

    private var backgroundLayer: some View {
        Color(.navy)
            .overlay {
                Image(.backgroundMain)
                    .resizable()
                    .scaledToFill()
            }
            .clipped()
            .ignoresSafeArea()
    }

    private var headerBlock: some View {
        HStack(spacing: 14) {
            backButton
            VStack(alignment: .leading, spacing: 8) {
                stepStrokes
                Text(viewModel.stepCaption)
                    .font(AppFont.label(12))
                    .tracking(1.3)
                    .textCase(.uppercase)
                    .foregroundStyle(Color(.mist))
            }
            Spacer(minLength: 0)
        }
        .padding(.top, Metrics.headerTop)
        .padding(.horizontal, Metrics.side)
        .padding(.bottom, 8)
    }

    @ViewBuilder
    private var backButton: some View {
        if viewModel.isFirst {
            Image(.iconSnowflake)
                .renderingMode(.template)
                .resizable()
                .frame(width: 22, height: 22)
                .foregroundStyle(Color(.emerald))
                .frame(width: 40, height: 40)
        } else {
            SymbolCircleButton(systemName: "chevron.left", action: viewModel.back)
        }
    }

    private var stepStrokes: some View {
        HStack(spacing: 6) {
            ForEach(viewModel.pages) { page in
                Capsule()
                    .fill(page.id <= viewModel.index ? Color(.emerald) : Color(.hairline))
                    .frame(width: page.id == viewModel.index ? 34 : 16, height: 4)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: viewModel.index)
    }

    private var pageScroll: some View {
        ScrollView {
            pageContent
                .id(viewModel.index)
                .transition(.pageFlip)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .animation(.spring(response: 0.6, dampingFraction: 0.84), value: viewModel.index)
    }

    private var pageContent: some View {
        VStack(alignment: .leading, spacing: 22) {
            ornamentRow
            titleBlock
            interactiveBlock
        }
        .padding(.horizontal, Metrics.side)
        .padding(.bottom, 24)
    }

    private var ornamentRow: some View {
        HStack(alignment: .top) {
            Text(viewModel.page.number)
                .font(AppFont.display(84))
                .foregroundStyle(Color(.frost).opacity(0.08))
                .padding(.top, 36)
            Spacer()
            SwingingOrnament(image: viewModel.page.ornament, height: 170, phase: Double(viewModel.index))
                .padding(.trailing, 18)
        }
        .frame(height: 176, alignment: .top)
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(viewModel.page.title)
                .font(AppFont.display(34))
                .foregroundStyle(Color(.frost))
                .fixedSize(horizontal: false, vertical: true)
            Text(viewModel.page.message)
                .font(AppFont.medium(16))
                .foregroundStyle(Color(.mist))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private var interactiveBlock: some View {
        switch viewModel.index {
        case 0: sheetPreview
        case 1: firstLineBlock
        default: settingsBlock
        }
    }

    private var sheetPreview: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(viewModel.sheetCaption)
                .font(AppFont.label(12))
                .tracking(1.2)
                .textCase(.uppercase)
                .foregroundStyle(Color(.berry))
                .padding(.leading, 64)
                .padding(.top, 22)
                .padding(.bottom, 8)
            ForEach(viewModel.previewLines) { line in
                HStack {
                    Text(line.exercise)
                        .font(AppFont.strong(16))
                        .foregroundStyle(Color(.paperInk))
                    Spacer()
                    Text(line.figures)
                        .font(AppFont.figure(15))
                        .foregroundStyle(Color(.emeraldDeep))
                }
                .padding(.leading, 64)
                .padding(.trailing, 20)
                .frame(height: 34)
            }
            Spacer()
                .frame(height: 18)
        }
        .background {
            ZStack {
                RoundedRectangle(cornerRadius: Metrics.card, style: .continuous)
                    .fill(Color(.paper))
                RuledPaper(spacing: 34, marginX: 48)
                    .clipShape(RoundedRectangle(cornerRadius: Metrics.card, style: .continuous))
            }
        }
        .rotationEffect(.degrees(-1.5))
        .padding(.top, 6)
    }

    private var firstLineBlock: some View {
        VStack(alignment: .leading, spacing: 14) {
            FieldBox(title: "First exercise", prompt: "Bench Press", text: $viewModel.exerciseInput)
            FlowLayout(spacing: 8) {
                ForEach(viewModel.suggestions, id: \.self) { title in
                    SuggestionChip(title: title) { viewModel.pick(title) }
                }
            }
        }
    }

    private var settingsBlock: some View {
        VStack(alignment: .leading, spacing: 18) {
            lastTimePreview
            settingRow(title: "Where you train") {
                StampSegment(options: viewModel.placeOptions, selected: viewModel.place, onSelect: viewModel.selectPlace)
            }
            settingRow(title: "How you count") {
                StampSegment(options: viewModel.unitOptions, selected: viewModel.unit, onSelect: viewModel.selectUnit)
            }
        }
    }

    private var lastTimePreview: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text(viewModel.lastTimeExercise)
                    .font(AppFont.title(17))
                    .foregroundStyle(Color(.paperInk))
                    .fixedSize(horizontal: false, vertical: true)
                Text(viewModel.todayCaption)
                    .font(AppFont.figure(14))
                    .foregroundStyle(Color(.emeraldDeep))
                Text(viewModel.lastTimeCaption)
                    .font(AppFont.medium(13))
                    .foregroundStyle(Color(.paperInk).opacity(0.55))
            }
            Spacer(minLength: 8)
            Image(.stampUp)
                .resizable()
                .frame(width: 54, height: 54)
                .rotationEffect(.degrees(-14))
        }
        .padding(18)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color(.paper)))
    }

    private func settingRow<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(AppFont.label(11))
                .tracking(1.2)
                .textCase(.uppercase)
                .foregroundStyle(Color(.mist))
            content()
        }
    }

    private var footerBlock: some View {
        VStack(spacing: 10) {
            if !viewModel.hint.isEmpty {
                Text(viewModel.hint)
                    .font(AppFont.medium(13))
                    .foregroundStyle(Color(.gold))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(viewModel.primaryTitle, action: viewModel.next)
                .buttonStyle(EmeraldButtonStyle())
                .disabled(!viewModel.canContinue)
        }
        .padding(.horizontal, Metrics.side)
        .padding(.top, 10)
        .padding(.bottom, 12)
        .animation(.easeInOut(duration: 0.2), value: viewModel.canContinue)
    }
}
