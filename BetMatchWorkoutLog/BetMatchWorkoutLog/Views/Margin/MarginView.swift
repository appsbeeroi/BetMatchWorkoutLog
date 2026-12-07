import SwiftUI

struct MarginView: View {
    @StateObject private var viewModel = MarginViewModel()

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(eyebrow: "Notes in the margin", title: "Margin")
                .padding(.bottom, 8)
            contentScroll
        }
        .overlay(alignment: .top) { toastLayer }
        .slip($viewModel.slip, text: $viewModel.slipText)
        .fullScreenCover(isPresented: $viewModel.isPrivacyOpen) {
            PrivacyView()
        }
    }

    private var contentScroll: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                weightBlock
                placeBlock
                weekBlock
                soundBlock
                journalBlock
                aboutBlock
                footerBlock
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, 8)
            .padding(.bottom, Metrics.bottomRoom)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private var weightBlock: some View {
        marginCard(title: "Weight", icon: .iconPlates) {
            StampSegment(options: viewModel.units, selected: viewModel.unit, onSelect: viewModel.selectUnit)
            caption(viewModel.unitCaption)
            label("Empty bar for the plate math")
            HStack(spacing: 8) {
                ForEach(viewModel.barOptions, id: \.self) { value in
                    StampChip(title: viewModel.barTitle(value), isOn: viewModel.isBar(value)) { viewModel.selectBar(value) }
                }
                Spacer(minLength: 0)
            }
        }
    }

    private var placeBlock: some View {
        marginCard(title: "Where you train", icon: .tabSheet) {
            StampSegment(options: viewModel.places, selected: viewModel.place, onSelect: viewModel.selectPlace)
            label("Usual spot")
            TextField("", text: $viewModel.spotInput, prompt: Text("Gym name or a corner of the room").foregroundStyle(Color(.mist).opacity(0.6)))
                .font(AppFont.strong(16))
                .foregroundStyle(Color(.frost))
                .tint(Color(.emerald))
                .submitLabel(.done)
                .onSubmit(viewModel.commitSpot)
                .onChange(of: viewModel.spotInput) { _, _ in viewModel.commitSpot() }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color(.midnight).opacity(0.55))
                        .overlay {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(Color(.hairline), lineWidth: 1)
                        }
                }
            caption("New sheets open with this place already written.")
        }
    }

    private var weekBlock: some View {
        marginCard(title: "Week", icon: .tabWeek) {
            label("Week starts on")
            StampSegment(options: viewModel.weekStarts, selected: viewModel.weekStartsMonday, onSelect: viewModel.selectWeekStart)
            CounterStepper(
                value: viewModel.aimValue,
                caption: "Workouts aim",
                onMinus: { viewModel.changeAim(by: -1) },
                onPlus: { viewModel.changeAim(by: 1) }
            )
            .padding(.top, 4)
        }
    }

    private var soundBlock: some View {
        marginCard(title: "Sounds", icon: .iconSnowflake) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Paper and plate sounds")
                        .font(AppFont.strong(16))
                        .foregroundStyle(Color(.frost))
                    Text("Quiet, and they follow the silent switch.")
                        .font(AppFont.medium(13))
                        .foregroundStyle(Color(.mist))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                NibSwitch(isOn: viewModel.soundsOn, action: viewModel.toggleSounds)
            }
            label("Listen")
            HStack(spacing: 8) {
                ForEach(viewModel.soundPreviews) { item in
                    SuggestionChip(title: item.id, onPaper: false) { viewModel.preview(item) }
                }
                Spacer(minLength: 0)
            }
        }
    }

    private var journalBlock: some View {
        marginCard(title: "Journal", icon: .iconStamp) {
            caption(viewModel.journalCaption)
            Button("Erase the journal", action: viewModel.requestErase)
                .buttonStyle(PanelButtonStyle(tint: Color(.berry)))
        }
    }

    private var aboutBlock: some View {
        Button(action: viewModel.openPrivacy) {
            HStack(spacing: 14) {
                Image(systemName: "lock.shield")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color(.midnight))
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(LinearGradient.emeraldGlow))
                VStack(alignment: .leading, spacing: 3) {
                    Text("Privacy Policy")
                        .font(AppFont.title(17))
                        .foregroundStyle(Color(.frost))
                    Text("How the journal treats your data")
                        .font(AppFont.medium(13))
                        .foregroundStyle(Color(.mist))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color(.emerald))
            }
            .padding(16)
            .background {
                RoundedRectangle(cornerRadius: Metrics.card, style: .continuous)
                    .fill(LinearGradient.panelSheen)
                    .overlay {
                        RoundedRectangle(cornerRadius: Metrics.card, style: .continuous)
                            .strokeBorder(Color(.emerald).opacity(0.45), lineWidth: 1)
                    }
            }
        }
        .buttonStyle(PressableStyle())
    }

    private var footerBlock: some View {
        VStack(spacing: 10) {
            HStack(spacing: 14) {
                Image(.ornamentEmerald)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 34)
                Image(.ornamentGold)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 40)
                Image(.ornamentFrost)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 34)
            }
            Text(viewModel.versionCaption)
                .font(AppFont.strong(13))
                .foregroundStyle(Color(.mist))
            Text("A notebook for sets, reps and weight. Not a calorie counter and not a medical program.")
                .font(AppFont.text(12))
                .foregroundStyle(Color(.mist).opacity(0.75))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 6)
    }

    private func marginCard<Content: View>(title: String, icon: ImageResource, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(icon)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 20, height: 20)
                    .foregroundStyle(Color(.emerald))
                Text(title)
                    .font(AppFont.title(18))
                    .foregroundStyle(Color(.frost))
            }
            content()
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: Metrics.card, style: .continuous)
                .fill(Color(.panel).opacity(0.85))
                .overlay(alignment: .leading) {
                    Rectangle()
                        .fill(Color(.berry).opacity(0.55))
                        .frame(width: 2)
                        .padding(.vertical, 18)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: Metrics.card, style: .continuous)
                        .strokeBorder(LinearGradient.rim, lineWidth: 1)
                }
        }
    }

    private func label(_ text: String) -> some View {
        Text(text)
            .font(AppFont.label(11))
            .tracking(1.2)
            .textCase(.uppercase)
            .foregroundStyle(Color(.mist))
            .fixedSize(horizontal: false, vertical: true)
    }

    private func caption(_ text: String) -> some View {
        Text(text)
            .font(AppFont.medium(13))
            .foregroundStyle(Color(.mist))
            .fixedSize(horizontal: false, vertical: true)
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
