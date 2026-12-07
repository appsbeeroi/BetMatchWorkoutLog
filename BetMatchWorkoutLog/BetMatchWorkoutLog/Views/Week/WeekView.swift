import SwiftUI

struct WeekView: View {
    @StateObject private var viewModel = WeekViewModel()

    var body: some View {
        VStack(spacing: 0) {
            headerBlock
            contentScroll
        }
        .sheet(item: $viewModel.openedDay) { day in
            DayView(date: day.date)
                .presentationDetents([.medium, .large])
                .journalSheet()
        }
        .sheet(isPresented: $viewModel.isAimOpen) {
            AimView(viewModel: viewModel)
                .presentationDetents([.large])
                .journalSheet()
        }
    }

    private var headerBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScreenHeader(eyebrow: viewModel.eyebrow, title: "Week") {
                HStack(spacing: 8) {
                    SymbolCircleButton(systemName: "chevron.left", size: 44, action: viewModel.previousWeek)
                    SymbolCircleButton(systemName: "chevron.right", size: 44, action: viewModel.nextWeek)
                        .opacity(viewModel.canGoForward ? 1 : 0.3)
                        .disabled(!viewModel.canGoForward)
                }
            }
            Text(viewModel.rangeCaption)
                .font(AppFont.figure(15))
                .foregroundStyle(Color(.gold))
                .padding(.horizontal, Metrics.side)
                .padding(.bottom, 12)
        }
    }

    private var contentScroll: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                rackBlock
                if viewModel.isEmptyWeek {
                    EmptyStateView(image: .emptyWeek, title: "A quiet week so far", message: "Tap a day on the rack to open a sheet for it.")
                }
                statsBlock
                aimBlock
                watchBlock
                noteBlock
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, 6)
            .padding(.bottom, Metrics.bottomRoom)
            .animation(.spring(response: 0.5, dampingFraction: 0.85), value: viewModel.offset)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private var rackBlock: some View {
        ZStack {
            Capsule()
                .fill(LinearGradient(colors: [Color(.frost).opacity(0.5), Color(.mist).opacity(0.3)], startPoint: .top, endPoint: .bottom))
                .frame(height: 5)
                .padding(.horizontal, 4)
                .offset(y: -2)
            HStack(spacing: 0) {
                ForEach(viewModel.days) { day in
                    dayPlate(day)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.vertical, 18)
        .background {
            RoundedRectangle(cornerRadius: Metrics.card, style: .continuous)
                .fill(Color(.midnight).opacity(0.45))
                .overlay {
                    RoundedRectangle(cornerRadius: Metrics.card, style: .continuous)
                        .strokeBorder(LinearGradient.rim, lineWidth: 1)
                }
        }
    }

    private func dayPlate(_ day: WeekViewModel.Day) -> some View {
        Button {
            viewModel.openDay(day)
        } label: {
            VStack(spacing: 8) {
                Text(day.letter)
                    .font(AppFont.label(12))
                    .foregroundStyle(day.isToday ? Color(.gold) : Color(.mist))
                plate(day)
                Text(day.number)
                    .font(AppFont.figure(12))
                    .foregroundStyle(Color(.frost).opacity(0.8))
            }
        }
        .buttonStyle(PressableStyle())
    }

    private func plate(_ day: WeekViewModel.Day) -> some View {
        ZStack {
            if day.count > 0 {
                Circle()
                    .fill(LinearGradient.emeraldGlow)
                Circle()
                    .strokeBorder(Color.white.opacity(0.35), lineWidth: 1)
                    .padding(4)
            } else {
                Circle()
                    .fill(Color(.panel))
                Circle()
                    .strokeBorder(Color(.hairline), lineWidth: 1.5)
            }
            Circle()
                .fill(Color(.navy))
                .frame(width: 9, height: 9)
            if day.count > 1 {
                Text("\(day.count)")
                    .font(AppFont.label(10))
                    .foregroundStyle(Color(.midnight))
                    .frame(width: 17, height: 17)
                    .background(Circle().fill(Color(.gold)))
                    .offset(x: 15, y: -15)
            }
        }
        .frame(width: 40, height: 40)
        .overlay {
            if day.isToday {
                Circle()
                    .strokeBorder(Color(.gold), lineWidth: 1.5)
                    .padding(-5)
            }
        }
    }

    private var statsBlock: some View {
        HStack(spacing: 10) {
            ForEach(viewModel.stats) { stat in
                VStack(alignment: .leading, spacing: 6) {
                    Text(stat.value)
                        .font(AppFont.display(34))
                        .foregroundStyle(stat.id == 0 ? Color(.emerald) : (stat.id == 1 ? Color(.gold) : Color(.frost)))
                        .contentTransition(.numericText())
                    Text(stat.caption)
                        .font(AppFont.label(11))
                        .tracking(1)
                        .textCase(.uppercase)
                        .foregroundStyle(Color(.mist))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .background {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(LinearGradient.panelSheen)
                        .overlay {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .strokeBorder(LinearGradient.rim, lineWidth: 1)
                        }
                }
            }
        }
    }

    private var aimBlock: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Weekly aim")
                        .font(AppFont.label(11))
                        .tracking(1.2)
                        .textCase(.uppercase)
                        .foregroundStyle(Color(.mist))
                    Text(viewModel.aimCaption)
                        .font(AppFont.title(20))
                        .foregroundStyle(Color(.frost))
                }
                Spacer()
                Button("Adjust", action: viewModel.presentAim)
                    .font(AppFont.strong(14))
                    .foregroundStyle(Color(.emerald))
                    .buttonStyle(PressableStyle())
            }
            HStack(alignment: .top, spacing: 6) {
                ForEach(Array(viewModel.aimSlots.enumerated()), id: \.offset) { index, reached in
                    SwingingOrnament(image: reached ? .ornamentGold : .ornamentFrost, height: 62, phase: Double(index) * 0.8)
                        .opacity(reached ? 1 : 0.35)
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 64)
            Text(viewModel.aimMessage)
                .font(AppFont.medium(14))
                .foregroundStyle(Color(.mist))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .background(blockSurface)
    }

    private var watchBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Watching")
                    .font(AppFont.label(11))
                    .tracking(1.2)
                    .textCase(.uppercase)
                    .foregroundStyle(Color(.mist))
                Spacer()
                Button(viewModel.watchedTitle == nil ? "Pick one" : "Change", action: viewModel.presentAim)
                    .font(AppFont.strong(14))
                    .foregroundStyle(Color(.emerald))
                    .buttonStyle(PressableStyle())
            }
            if let title = viewModel.watchedTitle {
                Text(title)
                    .font(AppFont.title(20))
                    .foregroundStyle(Color(.frost))
                    .fixedSize(horizontal: false, vertical: true)
                if viewModel.watchRows.isEmpty {
                    Text(viewModel.watchEmptyCaption)
                        .font(AppFont.medium(14))
                        .foregroundStyle(Color(.mist))
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    ForEach(viewModel.watchRows) { row in
                        watchRow(row)
                    }
                }
            } else {
                Text("Follow one exercise and its lines for the week show up here, day by day.")
                    .font(AppFont.medium(14))
                    .foregroundStyle(Color(.mist))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(18)
        .background(blockSurface)
    }

    private func watchRow(_ row: WeekViewModel.WatchRow) -> some View {
        HStack(spacing: 10) {
            Text(row.day)
                .font(AppFont.strong(14))
                .foregroundStyle(Color(.mist))
                .frame(width: 104, alignment: .leading)
            Text(row.figures)
                .font(AppFont.figure(15))
                .foregroundStyle(Color(.frost))
            Spacer(minLength: 4)
            if row.isUp {
                Image(.stampUp)
                    .resizable()
                    .frame(width: 26, height: 26)
            }
        }
        .padding(.vertical, 4)
    }

    private var noteBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("One line about the week")
                .font(AppFont.label(11))
                .tracking(1.2)
                .textCase(.uppercase)
                .foregroundStyle(Color(.mist))
            TextField("", text: $viewModel.noteInput, prompt: Text("Deload, travel, new program").foregroundStyle(Color(.paperInk).opacity(0.35)), axis: .vertical)
                .font(AppFont.strong(16))
                .foregroundStyle(Color(.paperInk))
                .tint(Color(.emeraldDeep))
                .onSubmit(viewModel.commitNote)
                .onChange(of: viewModel.noteInput) { _, _ in viewModel.commitNote() }
                .padding(16)
                .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color(.paper)))
                .rotationEffect(.degrees(-0.6))
        }
    }

    private var blockSurface: some View {
        RoundedRectangle(cornerRadius: Metrics.card, style: .continuous)
            .fill(Color(.panel).opacity(0.85))
            .overlay {
                RoundedRectangle(cornerRadius: Metrics.card, style: .continuous)
                    .strokeBorder(LinearGradient.rim, lineWidth: 1)
            }
    }
}
