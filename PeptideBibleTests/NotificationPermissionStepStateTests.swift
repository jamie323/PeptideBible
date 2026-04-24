import UserNotifications
import XCTest
@testable import PeptideBible

final class NotificationPermissionStepStateTests: XCTestCase {
    func testMapsReadyToAskState() {
        XCTAssertEqual(NotificationPermissionStepState(status: .notDetermined), .readyToAsk)
    }

    func testMapsAuthorizedState() {
        XCTAssertEqual(NotificationPermissionStepState(status: .authorized), .authorized)
        XCTAssertEqual(NotificationPermissionStepState(status: .provisional), .authorized)
        XCTAssertEqual(NotificationPermissionStepState(status: .ephemeral), .authorized)
    }

    func testMapsDeniedState() {
        XCTAssertEqual(NotificationPermissionStepState(status: .denied), .denied)
    }
}
