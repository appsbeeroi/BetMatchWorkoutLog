import SwiftUI

struct EmptyStateView: View {
    let image: ImageResource
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 14) {
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(width: 170, height: 170)
            Text(title)
                .font(AppFont.title(20))
                .foregroundStyle(Color(.frost))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(message)
                .font(AppFont.medium(15))
                .foregroundStyle(Color(.mist))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity)
    }
}

struct ToastBanner: View {
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(.stampUp)
                .resizable()
                .frame(width: 26, height: 26)
            Text(text)
                .font(AppFont.strong(14))
                .foregroundStyle(Color(.frost))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.leading, 10)
        .padding(.trailing, 18)
        .padding(.vertical, 10)
        .background {
            Capsule()
                .fill(Color(.midnight).opacity(0.94))
                .overlay(Capsule().strokeBorder(Color(.emerald).opacity(0.5), lineWidth: 1))
                .shadow(color: .black.opacity(0.35), radius: 16, y: 8)
        }
        .padding(.horizontal, Metrics.side)
    }
}
