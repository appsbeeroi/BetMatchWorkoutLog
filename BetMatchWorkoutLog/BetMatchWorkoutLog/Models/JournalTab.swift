import SwiftUI

enum JournalTab: Int, CaseIterable, Identifiable {
    case sheet
    case dates
    case week
    case names
    case margin

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .sheet: "Sheet"
        case .dates: "Dates"
        case .week: "Week"
        case .names: "Names"
        case .margin: "Margin"
        }
    }

    var icon: ImageResource {
        switch self {
        case .sheet: .tabSheet
        case .dates: .tabDates
        case .week: .tabWeek
        case .names: .tabNames
        case .margin: .iconMargin
        }
    }

    var iconFill: ImageResource {
        switch self {
        case .sheet: .tabSheetFill
        case .dates: .tabDatesFill
        case .week: .tabWeekFill
        case .names: .tabNamesFill
        case .margin: .iconMarginFill
        }
    }
}
