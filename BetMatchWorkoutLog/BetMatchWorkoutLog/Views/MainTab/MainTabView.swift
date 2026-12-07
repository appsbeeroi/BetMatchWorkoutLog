import SwiftUI

struct MainTabView: View {
    @StateObject private var viewModel = MainTabViewModel()

    var body: some View {
        ZStack {
            backgroundLayer
            pageLayer
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            tabBarLayer
        }
        .onPreferenceChange(SlipActiveKey.self) { active in
            viewModel.setSlipActive(active)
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

    private var pageLayer: some View {
        ZStack {
            currentPage
                .id(viewModel.selected)
                .transition(.pageFlip)
        }
        .animation(.spring(response: 0.55, dampingFraction: 0.86), value: viewModel.selected)
    }

    @ViewBuilder
    private var currentPage: some View {
        switch viewModel.selected {
        case .sheet: SheetView()
        case .dates: DatesView()
        case .week: WeekView()
        case .names: NamesView()
        case .margin: MarginView()
        }
    }

    private var tabBarLayer: some View {
        JournalTabBar(tabs: viewModel.tabs, selected: viewModel.selected, onSelect: viewModel.select)
            .opacity(viewModel.isBarHidden ? 0 : 1)
            .offset(y: viewModel.isBarHidden ? 120 : 0)
            .frame(height: viewModel.isBarHidden ? 0 : nil, alignment: .top)
            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: viewModel.isBarHidden)
    }
}
