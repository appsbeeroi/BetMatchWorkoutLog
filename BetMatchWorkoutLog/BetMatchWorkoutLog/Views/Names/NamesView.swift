import SwiftUI

struct NamesView: View {
    @StateObject private var viewModel = NamesViewModel()

    var body: some View {
        VStack(spacing: 0) {
            headerBlock
            searchField
            listBlock
        }
        .overlay(alignment: .top) { toastLayer }
        .slip($viewModel.slip, text: $viewModel.slipText)
        .sheet(item: $viewModel.openedName) { token in
            NameCardView(nameID: token.id)
                .journalSheet()
        }
    }

    private var headerBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScreenHeader(eyebrow: viewModel.countCaption, title: "Names") {
                IconCircleButton(icon: .iconQuickLine, tint: Color(.emerald), action: viewModel.requestAdd)
            }
        }
        .padding(.bottom, 12)
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color(.mist))
            TextField("", text: $viewModel.query, prompt: Text("Find a name").foregroundStyle(Color(.mist).opacity(0.6)))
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
        .padding(.bottom, 8)
    }

    private var listBlock: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 18) {
                    if viewModel.isEmpty {
                        emptyBlock
                    }
                    ForEach(viewModel.sections) { section in
                        Section {
                            sectionCard(section)
                        } header: {
                            sectionHeader(section)
                        }
                        .id(section.id)
                    }
                    hiddenToggle
                }
                .padding(.leading, Metrics.side)
                .padding(.trailing, 44)
                .padding(.top, 8)
                .padding(.bottom, Metrics.bottomRoom)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .overlay(alignment: .trailing) { alphabetEdge }
            .onChange(of: viewModel.jumpTarget) { _, target in
                guard let target else { return }
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    proxy.scrollTo(target, anchor: .top)
                }
                viewModel.jumpTarget = nil
            }
        }
    }

    private var emptyBlock: some View {
        VStack(spacing: 16) {
            EmptyStateView(image: .emptyNames, title: viewModel.emptyTitle, message: viewModel.emptyMessage)
            Button("Add a name", action: viewModel.requestAdd)
                .buttonStyle(EmeraldButtonStyle())
        }
    }

    private func sectionHeader(_ section: NamesViewModel.Section) -> some View {
        HStack(spacing: 10) {
            Text(section.id)
                .font(AppFont.display(section.id == NamesViewModel.hiddenSectionID ? 18 : 26))
                .foregroundStyle(section.id == NamesViewModel.hiddenSectionID ? Color(.mist) : Color(.gold))
            Rectangle()
                .fill(Color(.hairline))
                .frame(height: 1)
        }
        .padding(.vertical, 4)
    }

    private func sectionCard(_ section: NamesViewModel.Section) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(section.entries.enumerated()), id: \.element.id) { index, entry in
                nameRow(entry)
                if index < section.entries.count - 1 {
                    Rectangle()
                        .fill(Color(.hairline).opacity(0.7))
                        .frame(height: 1)
                        .padding(.leading, 46)
                }
            }
        }
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(.panel).opacity(0.85))
                .overlay {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(LinearGradient.rim, lineWidth: 1)
                }
        }
    }

    private func nameRow(_ entry: NamesViewModel.Entry) -> some View {
        Button {
            viewModel.open(entry)
        } label: {
            HStack(spacing: 12) {
                Image(entry.isWritten ? .iconPlates : .iconSnowflake)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 20, height: 20)
                    .foregroundStyle(entry.isWritten ? Color(.emerald) : Color(.mist).opacity(0.6))
                VStack(alignment: .leading, spacing: 3) {
                    Text(entry.title)
                        .font(AppFont.strong(16))
                        .foregroundStyle(entry.isHidden ? Color(.mist) : Color(.frost))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(entry.detail)
                        .font(AppFont.medium(13))
                        .foregroundStyle(entry.isWritten ? Color(.emeraldSoft) : Color(.mist))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                if entry.isHidden {
                    Button("Restore") { viewModel.restore(entry) }
                        .font(AppFont.strong(13))
                        .foregroundStyle(Color(.emerald))
                        .buttonStyle(PressableStyle())
                } else {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color(.mist).opacity(0.6))
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
    }

    @ViewBuilder
    private var hiddenToggle: some View {
        if let title = viewModel.hiddenToggleTitle {
            Button(title, action: viewModel.toggleHidden)
                .buttonStyle(PanelButtonStyle(tint: Color(.mist)))
                .padding(.top, 4)
        }
    }

    private var alphabetEdge: some View {
        VStack(spacing: 2) {
            ForEach(viewModel.letters, id: \.self) { letter in
                Button {
                    viewModel.jump(to: letter)
                } label: {
                    Text(letter)
                        .font(AppFont.label(11))
                        .foregroundStyle(Color(.emeraldSoft))
                        .frame(width: 28, height: 17)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressableStyle())
            }
        }
        .padding(.vertical, 8)
        .background {
            Capsule()
                .fill(Color(.midnight).opacity(0.5))
        }
        .padding(.trailing, 8)
    }

    private var toastLayer: some View {
        ZStack {
            if let toast = viewModel.toast {
                ToastBanner(text: toast)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .padding(.top, 70)
        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: viewModel.toast)
    }
}
