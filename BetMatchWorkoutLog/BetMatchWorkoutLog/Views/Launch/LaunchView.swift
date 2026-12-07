import SwiftUI

struct LaunchView: View {
    @StateObject private var viewModel = LaunchViewModel()

    var body: some View {
        ZStack {
            switch viewModel.phase {
            case .loading:
                coverScreen
                    .transition(.opacity)
            case .intro:
                OnboardingView(onFinish: viewModel.finishIntro)
                    .transition(.pageFlip)
            case .journal:
                MainTabView()
                    .transition(.pageFlip)
            }
        }
        .animation(.spring(response: 0.75, dampingFraction: 0.86), value: viewModel.phase)
        .onAppear(perform: viewModel.start)
    }

    private var coverScreen: some View {
        ZStack {
            backgroundLayer
            SnowfallView(flakes: viewModel.flakes)
                .ignoresSafeArea()
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                titleBlock
                Spacer()
                    .frame(height: 44)
                loaderBlock
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 40)
        }
    }

    private var backgroundLayer: some View {
        Color(.midnight)
            .overlay {
                Image(.backgroundLaunch)
                    .resizable()
                    .scaledToFill()
            }
            .clipped()
            .ignoresSafeArea()
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 16) {
            yearRow
            Text(viewModel.title)
                .font(AppFont.display(54))
                .foregroundStyle(Color(.frost))
                .fixedSize(horizontal: false, vertical: true)
            subtitleRow
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var yearRow: some View {
        HStack(spacing: 12) {
            Text(viewModel.yearTitle)
                .font(AppFont.display(15))
                .tracking(5)
                .foregroundStyle(Color(.gold))
            Capsule()
                .fill(Color(.gold).opacity(0.6))
                .frame(width: 34, height: 1.5)
            Text(viewModel.tagline)
                .font(AppFont.label(12))
                .tracking(1.2)
                .textCase(.uppercase)
                .foregroundStyle(Color(.mist))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var subtitleRow: some View {
        HStack(spacing: 12) {
            ForEach(Array(viewModel.subtitleParts.enumerated()), id: \.offset) { index, part in
                if index > 0 {
                    Circle()
                        .fill(Color(.emerald))
                        .frame(width: 6, height: 6)
                }
                Text(part)
                    .font(AppFont.figure(18))
                    .foregroundStyle(Color(.frost).opacity(0.88))
            }
        }
    }

    private var loaderBlock: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text(viewModel.statusLine)
                    .font(AppFont.medium(14))
                    .foregroundStyle(Color(.mist))
                    .fixedSize(horizontal: false, vertical: true)
                    .contentTransition(.opacity)
                Spacer(minLength: 12)
                Text(viewModel.progressCaption)
                    .font(AppFont.figure(13))
                    .foregroundStyle(Color(.frost))
                    .contentTransition(.numericText())
            }
            BarbellProgressView(progress: viewModel.progress)
        }
        .animation(.easeInOut(duration: 0.55), value: viewModel.progress)
    }
}
