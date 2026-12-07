import SwiftUI

struct SheetTopBar: View {
    let eyebrow: String
    let title: String
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            grabber
            HStack(alignment: .top, spacing: 12) {
                titleBlock
                Spacer(minLength: 8)
                SymbolCircleButton(systemName: "xmark", action: onClose)
            }
        }
        .padding(.top, Metrics.headerTop)
        .padding(.horizontal, Metrics.side)
        .padding(.bottom, 12)
    }

    private var grabber: some View {
        Capsule()
            .fill(Color(.hairline))
            .frame(width: 44, height: 5)
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(eyebrow)
                .font(AppFont.label(11))
                .tracking(1.4)
                .textCase(.uppercase)
                .foregroundStyle(Color(.gold))
                .fixedSize(horizontal: false, vertical: true)
            Text(title)
                .font(AppFont.display(26))
                .foregroundStyle(Color(.frost))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

extension View {
    func journalSheet() -> some View {
        self
            .presentationDragIndicator(.hidden)
            .presentationCornerRadius(34)
            .presentationBackground {
                Image(.backgroundSheet)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }
    }
}
