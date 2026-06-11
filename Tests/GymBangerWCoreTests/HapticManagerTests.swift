import XCTest
@testable import GymBangerWCore

final class MockHapticProvider: HapticFeedbackProvider {
    var playedAccents: [BeatAccent] = []

    func playHaptic(for accent: BeatAccent) {
        playedAccents.append(accent)
    }
}

final class HapticManagerTests: XCTestCase {

    // MARK: - Haptic Type Names

    func testHapticTypeNameForSilent() {
        XCTAssertEqual(HapticManager.hapticTypeName(for: .silent), "none")
    }

    func testHapticTypeNameForWeak() {
        XCTAssertEqual(HapticManager.hapticTypeName(for: .weak), "click")
    }

    func testHapticTypeNameForMedium() {
        XCTAssertEqual(HapticManager.hapticTypeName(for: .medium), "directionUp")
    }

    func testHapticTypeNameForStrong() {
        XCTAssertEqual(HapticManager.hapticTypeName(for: .strong), "notification")
    }

    func testAllAccentsHaveHapticTypeNames() {
        for accent in BeatAccent.allCases {
            let name = HapticManager.hapticTypeName(for: accent)
            XCTAssertFalse(name.isEmpty, "Accent \(accent) should have a haptic type name")
        }
    }

    // MARK: - Mock Provider

    func testMockProviderRecordsAccents() {
        let mock = MockHapticProvider()
        mock.playHaptic(for: .strong)
        mock.playHaptic(for: .weak)
        mock.playHaptic(for: .silent)
        XCTAssertEqual(mock.playedAccents, [.strong, .weak, .silent])
    }

    func testHapticManagerInitializes() {
        let manager = HapticManager()
        XCTAssertNotNil(manager)
    }
}
