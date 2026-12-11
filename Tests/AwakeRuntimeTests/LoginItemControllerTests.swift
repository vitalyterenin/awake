import ServiceManagement
import Testing
@testable import AwakeRuntime

@MainActor
private final class LoginItemStub: LoginItemService {
    var status: SMAppService.Status = .notRegistered
    var registrationStatus: SMAppService.Status = .enabled
    var fail = false
    var registrations = 0
    var removals = 0
    enum Failure: Error { case denied }

    func register() throws {
        registrations += 1
        if fail { throw Failure.denied }
        status = registrationStatus
    }

    func unregister() throws {
        removals += 1
        if fail { throw Failure.denied }
        status = .notRegistered
    }
}

@Test @MainActor func loginStartupChangesOnlyOnRequestAndCanBeDisabled() throws {
    let service = LoginItemStub()
    let controller = LoginItemController(service: service)
    #expect(!controller.isRegistered)
    #expect(service.registrations == 0)
    try controller.setEnabled(false)
    #expect(service.removals == 0)
    try controller.setEnabled(true)
    try controller.setEnabled(true)
    #expect(controller.status == .enabled)
    #expect(service.registrations == 1)
    try controller.setEnabled(false)
    #expect(controller.status == .notRegistered)
    #expect(service.removals == 1)
}

@Test @MainActor func pendingLoginApprovalIsVisibleAndCanBeCancelled() throws {
    let service = LoginItemStub()
    service.registrationStatus = .requiresApproval
    let controller = LoginItemController(service: service)
    try controller.setEnabled(true)
    #expect(controller.isRegistered)
    #expect(controller.status == .requiresApproval)
    try controller.setEnabled(true)
    #expect(service.registrations == 1)
    try controller.setEnabled(false)
    #expect(controller.status == .notRegistered)
    #expect(service.removals == 1)
}

@Test @MainActor func loginStartupReflectsExternalChangesAndFailedRequests() {
    let service = LoginItemStub()
    let controller = LoginItemController(service: service)
    service.fail = true
    #expect(throws: LoginItemStub.Failure.self) { try controller.setEnabled(true) }
    #expect(controller.status == .notRegistered)
    service.status = .enabled
    #expect(controller.isRegistered)
    #expect(throws: LoginItemStub.Failure.self) { try controller.setEnabled(false) }
    #expect(controller.status == .enabled)
    service.status = .requiresApproval
    #expect(controller.status == .requiresApproval)
    service.status = .notRegistered
    #expect(!controller.isRegistered)
}
