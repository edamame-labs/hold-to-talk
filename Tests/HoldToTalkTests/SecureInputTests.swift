import XCTest
@testable import HoldToTalk

final class SecureInputTests: XCTestCase {
    func testSecureEventInputBlocksEvenWithoutAccessibility() {
        XCTAssertTrue(TextInserter.isSecureInputActive(
            secureEventInput: { true },
            focusedSubrole: {
                XCTFail("A system block should not require an Accessibility query")
                return nil
            }
        ))
    }

    func testPasswordSubroleBlocksEvenWhenSecureEventInputIsOff() {
        XCTAssertTrue(TextInserter.isSecureInputActive(
            secureEventInput: { false },
            focusedSubrole: { "AXSecureTextField" }
        ))
    }

    func testOrdinaryFieldDoesNotBlockDictation() {
        XCTAssertFalse(TextInserter.isSecureInputActive(
            secureEventInput: { false },
            focusedSubrole: { "AXSearchField" }
        ))
    }

    func testPostEventOnlyAppsCanStillDictateWhenSecureEventInputIsOff() {
        XCTAssertFalse(TextInserter.isSecureInputActive(
            secureEventInput: { false },
            focusedSubrole: { nil }
        ))
    }
}
