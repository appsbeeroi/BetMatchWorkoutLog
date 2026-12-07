import Foundation
import Combine

final class TabRouter: ObservableObject {
    static let shared = TabRouter()

    @Published var selected: JournalTab = .sheet

    private init() {}
}
