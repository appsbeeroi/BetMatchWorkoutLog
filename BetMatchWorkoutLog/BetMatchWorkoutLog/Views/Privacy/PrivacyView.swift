import SwiftUI

struct PrivacyView: View {
    @StateObject private var viewModel = PrivacyViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            headerBlock
            progressLine
            pageBlock
        }
        .background(Color(.navy).ignoresSafeArea())
        .onChange(of: viewModel.shouldClose) { _, close in
            if close { dismiss() }
        }
    }

    private var headerBlock: some View {
        HStack(spacing: 12) {
            SymbolCircleButton(systemName: "xmark", size: 42, action: viewModel.close)
            VStack(spacing: 2) {
                Text(viewModel.title)
                    .font(AppFont.title(17))
                    .foregroundStyle(Color(.frost))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 5) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 10, weight: .bold))
                    Text(viewModel.hostCaption)
                        .font(AppFont.medium(12))
                }
                .foregroundStyle(Color(.emeraldSoft))
            }
            .frame(maxWidth: .infinity)
            HStack(spacing: 8) {
                SymbolCircleButton(systemName: "chevron.left", size: 42, action: viewModel.goBack)
                    .opacity(viewModel.canGoBack ? 1 : 0.3)
                    .disabled(!viewModel.canGoBack)
                SymbolCircleButton(systemName: "arrow.clockwise", size: 42, action: viewModel.reload)
            }
        }
        .padding(.horizontal, Metrics.side - 4)
        .padding(.top, Metrics.headerTop)
        .padding(.bottom, 12)
    }

    private var progressLine: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color(.hairline))
                Capsule()
                    .fill(LinearGradient.emeraldGlow)
                    .frame(width: proxy.size.width * viewModel.progress)
                    .opacity(viewModel.showsProgress ? 1 : 0)
            }
        }
        .frame(height: 2)
        .animation(.easeOut(duration: 0.25), value: viewModel.progress)
        .animation(.easeOut(duration: 0.3), value: viewModel.showsProgress)
    }

    private var pageBlock: some View {
        ZStack {
            JournalWebView(viewModel: viewModel)
                .opacity(viewModel.hasFailed ? 0 : 1)
            if viewModel.hasFailed {
                failedBlock
                    .transition(.pageFlip)
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.85), value: viewModel.hasFailed)
        .ignoresSafeArea(edges: .bottom)
    }

    private var failedBlock: some View {
        VStack(spacing: 18) {
            Image(.iconSnowflake)
                .renderingMode(.template)
                .resizable()
                .frame(width: 44, height: 44)
                .foregroundStyle(Color(.mist))
            Text("The page did not open")
                .font(AppFont.title(22))
                .foregroundStyle(Color(.frost))
                .multilineTextAlignment(.center)
            Text("Check the connection and try once more. The journal itself works without internet.")
                .font(AppFont.text(15))
                .foregroundStyle(Color(.mist))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Button("Try again", action: viewModel.reload)
                .buttonStyle(EmeraldButtonStyle())
                .padding(.top, 6)
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.navy))
    }
}
