import AppKit
import AVFoundation
import XCTest
@testable import HoldToTalk

final class DictationReliabilityTests: XCTestCase {
    func testUnicodeEventsPreserveSurrogatePairsAtChunkBoundaries() {
        for prefix in 18...21 {
            let text = String(repeating: "a", count: prefix) + "🎙️你好" + String(repeating: "😀", count: 25)
            let units = Array(text.utf16)
            var decoded = ""
            var start = 0
            while start < units.count {
                let end = TextInserter.unicodeChunkEnd(units, from: start)
                guard end > start, end - start <= 20 else { return XCTFail("Invalid event length") }
                decoded += String(decoding: units[start..<end], as: UTF16.self)
                start = end
            }
            XCTAssertEqual(decoded, text)
        }
    }

    func testDispatchIsNotConfirmationOrAnInvitationToRetry() {
        for name in ["clipboardPaste", "unicodeChunked", "keycodeTyping", "syntheticTyping"] {
            let report = TextInserter.InsertReport.sent(method: name, attempts: [])
            XCTAssertTrue(report.wasDispatched)
            XCTAssertFalse(report.success)
            XCTAssertFalse(report.confirmed)
            XCTAssertTrue(report.summary.contains("unconfirmed"))
            XCTAssertNil(report.userFacingError)
        }
    }

    func testFocusMustKeepEveryPreviouslyKnownIdentity() {
        let a = AXUIElementCreateApplication(getpid())
        let b = AXUIElementCreateSystemWide()
        let original = DictationFocus(window: a, field: b)
        XCTAssertTrue(original.matches(DictationFocus(window: AXUIElementCreateApplication(getpid()), field: b)))
        XCTAssertFalse(original.matches(DictationFocus(window: b, field: b)))
        XCTAssertFalse(original.matches(DictationFocus(window: a, field: a)))
        XCTAssertFalse(original.matches(DictationFocus(window: a, field: nil)))
        XCTAssertFalse(original.matches(DictationFocus(window: nil, field: b)))
        XCTAssertTrue(DictationFocus(window: nil, field: nil).matches(original))
    }

    @MainActor
    func testMissingTargetBlocksBeforeDispatch() async {
        let report = TextInserter.insert("test", targetPID: nil, originalFocus: nil)
        XCTAssertFalse(report.wasDispatched)
        XCTAssertEqual(report.failureReason, .wrongTargetApp)
    }

    @MainActor
    func testClipboardRestorationYieldsAndPreservesMultipleTypes() async throws {
        let board = NSPasteboard.withUniqueName()
        defer { board.releaseGlobally() }
        let clipboard = ClipboardRestoration(pasteboard: board)
        let item = NSPasteboardItem()
        item.setString("original", forType: .string)
        let type = NSPasteboard.PasteboardType("ai.holdtotalk.test")
        item.setData(Data([1, 2]), forType: type)
        XCTAssertTrue(board.writeObjects([item]))
        XCTAssertTrue(clipboard.stage("temporary", canWrite: { true }))
        await Task.yield()
        XCTAssertEqual(board.string(forType: .string), "temporary")
        try await Task.sleep(for: .milliseconds(700))
        XCTAssertEqual(board.string(forType: .string), "original")
        XCTAssertEqual(board.data(forType: type), Data([1, 2]))
    }

    @MainActor
    func testClipboardPreservesNewCopiesAndHandlesOverlappingPastes() async {
        let board = NSPasteboard.withUniqueName()
        defer { board.releaseGlobally() }
        let clipboard = ClipboardRestoration(pasteboard: board)
        board.setString("before", forType: .string)
        XCTAssertFalse(clipboard.stage("blocked", canWrite: { false }))
        XCTAssertEqual(board.string(forType: .string), "before")
        XCTAssertTrue(clipboard.stage("one", canWrite: { true }))
        XCTAssertTrue(clipboard.stage("two", canWrite: { true }))
        clipboard.restoreIfUnchanged()
        XCTAssertEqual(board.string(forType: .string), "before")
        XCTAssertTrue(clipboard.stage("three", canWrite: { true }))
        board.clearContents()
        board.setString("user copy", forType: .string)
        clipboard.restoreIfUnchanged()
        XCTAssertEqual(board.string(forType: .string), "user copy")
    }

    func testRejectsInvalidMicrophoneFormats() {
        for rate: Double in [0, -1, .nan, .infinity, .greatestFiniteMagnitude] {
            XCTAssertFalse(AudioRecorder.validInput(sampleRate: rate, channels: 1))
        }
        XCTAssertFalse(AudioRecorder.validInput(sampleRate: 48_000, channels: 0))
        for rate: Double in [16_000, 24_000, 44_100, 48_000] {
            XCTAssertTrue(AudioRecorder.validInput(sampleRate: rate, channels: 1))
        }
    }

    func testCaptureConversionAndDiscardBothEraseSourceBuffers() async throws {
        for discard in [false, true] {
            let format = try XCTUnwrap(AVAudioFormat(standardFormatWithSampleRate: 48_000, channels: 1))
            let buffer = try XCTUnwrap(AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 4800))
            buffer.frameLength = 4800
            let samples = try XCTUnwrap(buffer.floatChannelData?[0])
            samples.update(repeating: 0.25, count: 4800)
            let batch = AudioRecorder.CapturedAudio(buffers: [buffer])
            let output = await batch.processInBackground(discard: discard).value
            XCTAssertEqual(output.count, discard ? 0 : 1600, accuracy: 1)
            if !discard { XCTAssertEqual(output[800], 0.25, accuracy: 0.01) }
            XCTAssertTrue(UnsafeBufferPointer(start: samples, count: 4800).allSatisfy { $0 == 0 })
        }
    }
}
