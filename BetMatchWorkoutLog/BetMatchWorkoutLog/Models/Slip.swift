import Foundation

struct Slip: Identifiable {
    enum Role {
        case primary
        case destructive
        case quiet
    }

    struct Action: Identifiable {
        let id = UUID()
        let title: String
        let role: Role
        let handler: (String) -> Void

        init(_ title: String, role: Role = .primary, handler: @escaping (String) -> Void = { _ in }) {
            self.title = title
            self.role = role
            self.handler = handler
        }
    }

    let id = UUID()
    let title: String
    let message: String
    var fieldPlaceholder: String?
    var requiredText: String?
    let actions: [Action]
}
