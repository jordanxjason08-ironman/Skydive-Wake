import XCTest
@testable import WakeCore
final class WakeCoreTests: XCTestCase {
    func testVisibleTypingComposerStillListensAndEntersVoiceWithoutOpeningAgain(){
        let state=TargetSessionKind.observed(voice:"typing",visible:true)
        XCTAssertTrue(state.shouldListen)
        XCTAssertEqual(state.wakeAction,.enterVoice)
    }
    func testExistingVoiceConnectionAndMutedSessionStayUntouched(){
        for voice in ["listening","connecting","muted","active"] {
            let state=TargetSessionKind.observed(voice:voice,visible:true)
            XCTAssertFalse(state.shouldListen,voice)
            XCTAssertEqual(state.wakeAction,.none,voice)
        }
    }
    func testClosedWindowOpensButUnconfirmedVisibleStateWaits(){
        let absent=TargetSessionKind.observed(voice:"typing",visible:false)
        XCTAssertTrue(absent.shouldListen);XCTAssertEqual(absent.wakeAction,.openApplication)
        let unknown=TargetSessionKind.observed(voice:"unconfirmed",visible:true)
        XCTAssertFalse(unknown.shouldListen);XCTAssertEqual(unknown.wakeAction,.none)
    }
    func testVerifiedHotwordIsIndependentOfPrefixAndCase() {
        XCTAssertEqual(decoderHotwords(for:"唤醒 Skydive"),"SKYDIVE")
        XCTAssertEqual(decoderHotwords(for:"你好 skydive"),"SKYDIVE")
        XCTAssertEqual(decoderHotwords(for:"你好SKYDIVE"),"SKYDIVE")
        XCTAssertEqual(decoderHotwords(for:"你好"),"你好")
        XCTAssertEqual(decoderHotwords(for:"hello Skydive"),"HELLO\nSKYDIVE")
    }
    func testEmbeddedAndRevisions() {
        var m=WakeMatcher(phrase:"唤醒 Skydive")
        XCTAssertEqual(m.observe("我现在要唤醒 SKY"),0)
        XCTAssertEqual(m.observe("我现在要唤醒 SKYDIVE 帮我处理一下"),1)
        XCTAssertEqual(m.observe("我现在要唤醒 SKYDIVE 继续"),0)
        XCTAssertEqual(m.observe("我现在要唤醒 SKYDIVE 再唤醒 skydive"),1)
    }
    func testChineseAndCrossSegment() {
        var m=WakeMatcher(phrase:"你好")
        XCTAssertEqual(m.observe("我想说你"),0);m.endSegment("我想说你")
        XCTAssertEqual(m.observe("好请帮我"),1)
        XCTAssertEqual(m.observe("好请帮我"),0)
    }
    func testChangedPhraseStopsOldPhrase() {
        var m=WakeMatcher(phrase:"你好")
        XCTAssertEqual(m.observe("唤醒 SKYDIVE"),0)
        XCTAssertEqual(m.observe("我说你好再继续"),1)
    }
    func testPhraseValidation() throws {
        var s=WakeSettings();s.phrase=" \n "
        XCTAssertThrowsError(try s.validated()) {XCTAssertEqual($0 as? SettingsError,.emptyPhrase)}
        s.phrase="!!!";XCTAssertThrowsError(try s.validated()) {XCTAssertEqual($0 as? SettingsError,.unsupportedPhrase)}
        s.phrase=String(repeating:"你",count:41);XCTAssertThrowsError(try s.validated()) {XCTAssertEqual($0 as? SettingsError,.longPhrase)}
        s.phrase=" 你好 ";XCTAssertEqual(try s.validated().phrase,"你好")
    }
    func testPersistenceAndInvalidSaveKeepsPrevious() throws {
        let dir=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer{try? FileManager.default.removeItem(at:dir)}
        let store=SettingsStore(url:dir.appendingPathComponent("settings.json"))
        var s=WakeSettings();s.phrase="你好";try store.save(s)
        XCTAssertEqual(try store.load().phrase,"你好")
        s.phrase="";XCTAssertThrowsError(try store.save(s))
        XCTAssertEqual(try store.load().phrase,"你好")
        XCTAssertEqual((try FileManager.default.attributesOfItem(atPath:store.url.path)[.posixPermissions] as? NSNumber)?.intValue,0o600)
    }
    func testMalformedConfigIsNotSilentlyOverwritten() throws {
        let file=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer{try? FileManager.default.removeItem(at:file)}
        try Data("not-json".utf8).write(to:file)
        let store=SettingsStore(url:file);XCTAssertThrowsError(try store.load())
        XCTAssertEqual(try Data(contentsOf:file),Data("not-json".utf8))
    }
}
