import Foundation

public enum SessionWakeAction: Equatable {case openApplication,enterVoice,none}
public enum TargetSessionKind: Equatable {
    case inactive,typing,active,unknown
    public var shouldListen:Bool {self == .inactive || self == .typing}
    public var wakeAction:SessionWakeAction {
        switch self {case .inactive:return .openApplication;case .typing:return .enterVoice;case .active,.unknown:return .none}
    }
    public static func observed(voice:String,visible:Bool)->TargetSessionKind {
        guard visible else{return .inactive}
        if voice == "typing" {return .typing}
        if ["listening","connecting","muted","active"].contains(voice){return .active}
        return .unknown
    }
}

public func normalize(_ text: String) -> String {
    String(text.lowercased().unicodeScalars.filter {
        (97...122).contains($0.value) || (48...57).contains($0.value) || (0x4e00...0x9fff).contains($0.value)
    })
}
public enum SettingsError: LocalizedError, Equatable {
    case emptyPhrase, longPhrase, unsupportedPhrase
    public var errorDescription: String? {
        switch self {
        case .emptyPhrase: return "唤醒词没有填写。请输入中文或英文词句。"
        case .longPhrase: return "唤醒词超过 40 个字符。请缩短后再保存。"
        case .unsupportedPhrase: return "唤醒词需要包含中文、英文字母或数字，不能只填符号。"
        }
    }
}
public struct WakeSettings: Codable, Equatable {
    public var version = 1
    public var phrase = "唤醒 Skydive"
    public var microphoneUID = ""
    public var resumeOnLaunch = false
    public init() {}
    public func validated() throws -> WakeSettings {
        var value=self;value.phrase=value.phrase.trimmingCharacters(in:.whitespacesAndNewlines)
        if value.phrase.isEmpty { throw SettingsError.emptyPhrase }
        if value.phrase.count>40 { throw SettingsError.longPhrase }
        if normalize(value.phrase).isEmpty { throw SettingsError.unsupportedPhrase }
        return value
    }
}
public final class SettingsStore {
    public let url: URL
    public init(url: URL) { self.url=url }
    public func load() throws -> WakeSettings {
        guard FileManager.default.fileExists(atPath:url.path) else {return WakeSettings()}
        let value=try JSONDecoder().decode(WakeSettings.self,from:Data(contentsOf:url))
        guard value.version==1 else {throw CocoaError(.coderReadCorrupt)}
        return try value.validated()
    }
    public func save(_ input: WakeSettings) throws {
        let value=try input.validated()
        try FileManager.default.createDirectory(at:url.deletingLastPathComponent(),withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
        let data=try JSONEncoder().encode(value)
        try data.write(to:url,options:[.atomic])
        try FileManager.default.setAttributes([.posixPermissions:0o600],ofItemAtPath:url.path)
    }
}
public struct WakeMatcher {
    private let target: String
    private var carry=""
    private var seen=0
    public init(phrase: String) {target=normalize(phrase)}
    public mutating func observe(_ text: String) -> Int {
        guard !target.isEmpty else{return 0}
        let total=carry+normalize(text)
        let count=total.components(separatedBy:target).count-1
        let added=max(0,count-seen);seen=max(seen,count);return added
    }
    public mutating func endSegment(_ text: String) {
        carry=String((carry+normalize(text)).suffix(max(0,target.count-1)));seen=0
    }
}


/// The model's English BPE vocabulary is uppercase. Preserve the independently
/// verified standalone English hotword instead of coupling it to a new prefix.
public func decoderHotwords(for phrase: String) -> String {
    let expression=try! NSRegularExpression(pattern:"[A-Za-z]+")
    let source=phrase as NSString
    let english=expression.matches(in:phrase,range:NSRange(location:0,length:source.length)).map { source.substring(with:$0.range).uppercased() }
    if english.isEmpty {return phrase.uppercased()}
    var unique=[String]()
    for word in english where !unique.contains(word){unique.append(word)}
    return unique.joined(separator:"\n")
}
