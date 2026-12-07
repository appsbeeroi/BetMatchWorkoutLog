import SwiftUI

struct ScreenHeader<Trailing: View>: View {
    let eyebrow: String
    let title: String
    let trailing: Trailing

    init(eyebrow: String, title: String, @ViewBuilder trailing: () -> Trailing) {
        self.eyebrow = eyebrow
        self.title = title
        self.trailing = trailing()
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 12) {
            titleBlock
            Spacer(minLength: 8)
            trailing
        }
        .padding(.top, Metrics.headerTop)
        .padding(.horizontal, Metrics.side)
        .padding(.bottom, 14)
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            eyebrowRow
            Text(title)
                .font(AppFont.display(32))
                .foregroundStyle(Color(.frost))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var eyebrowRow: some View {
        HStack(spacing: 6) {
            Image(.iconSnowflake)
                .renderingMode(.template)
                .resizable()
                .frame(width: 12, height: 12)
            Text(eyebrow)
                .font(AppFont.label(12))
                .tracking(1.4)
                .textCase(.uppercase)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Color(.emerald))
    }
}

extension ScreenHeader where Trailing == EmptyView {
    init(eyebrow: String, title: String) {
        self.init(eyebrow: eyebrow, title: title) { EmptyView() }
    }
}
