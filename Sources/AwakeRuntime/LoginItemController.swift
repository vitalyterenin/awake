import ServiceManagement

@MainActor
protocol LoginItemService {
    var status: SMAppService.Status { get }
    func register() throws
    func unregister() throws
}

extension SMAppService: LoginItemService {}

@MainActor
package final class LoginItemController {
    private let service: any LoginItemService

    package convenience init() { self.init(service: SMAppService.mainApp) }

    init(service: any LoginItemService) { self.service = service }

    package var status: SMAppService.Status { service.status }
    package var isRegistered: Bool { status == .enabled || status == .requiresApproval }

    package func setEnabled(_ enabled: Bool) throws {
        if enabled {
            if !isRegistered { try service.register() }
        } else if isRegistered {
            try service.unregister()
        }
    }
}
