import XCTest
@testable import HoldToTalk

final class PermissionChecklistTests: XCTestCase {
    func testFreshInstallRequestsOnlyTheNextMissingPermission() {
        for mic in [true, false] {
            for keyboard in [true, false] {
                let state = PermissionChecklistState(microphone: mic, keyboard: keyboard, afterUpdate: false)
                XCTAssertEqual(state.granted(.microphone), mic)
                XCTAssertEqual(state.granted(.keyboardAccess), keyboard)
                XCTAssertEqual(state.next, !mic ? .microphone : !keyboard ? .keyboardAccess : nil)
                XCTAssertFalse(state.repairKeyboard)
            }
        }
    }

    func testUpgradeOnlySuggestsReaddingWhenTypingAccessIsMissing() {
        for mic in [true, false] {
            let missing = PermissionChecklistState(microphone: mic, keyboard: false, afterUpdate: true)
            XCTAssertTrue(missing.repairKeyboard)
            let restored = PermissionChecklistState(microphone: mic, keyboard: true, afterUpdate: true)
            XCTAssertFalse(restored.repairKeyboard)
            XCTAssertEqual(restored.next, mic ? nil : .microphone)
        }
    }
}
