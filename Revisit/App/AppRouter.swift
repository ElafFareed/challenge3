import SwiftUI

@Observable
final class AppRouter {
    var path: [Route] = []

    func push(_ route: Route) { path.append(route) }
    func pop() { if !path.isEmpty { path.removeLast() } }
    // يرجع لشاشة سابقة في نفس المسار
    func pop(to route: Route) {
        if let index = path.lastIndex(of: route) {
            path = Array(path[...index])
        }
    }
    func popToRoot() { path.removeAll() }
}
