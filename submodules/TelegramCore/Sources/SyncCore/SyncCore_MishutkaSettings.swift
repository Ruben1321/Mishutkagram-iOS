import Foundation
import Postbox

public struct MishutkaEditHistoryEntry: Equatable {
    public let timestamp: Int32
    public let text: String

    public init(timestamp: Int32, text: String) {
        self.timestamp = timestamp
        self.text = text
    }
}

public class EditHistoryMessageAttribute: MessageAttribute {
    public let entries: [MishutkaEditHistoryEntry]

    public init(entries: [MishutkaEditHistoryEntry]) {
        self.entries = entries
    }

    required public init(decoder: PostboxDecoder) {
        let count = Int(decoder.decodeInt32ForKey("c", orElse: 0))
        var parsed: [MishutkaEditHistoryEntry] = []
        for i in 0 ..< count {
            let timestamp = decoder.decodeInt32ForKey("t\(i)", orElse: 0)
            let text = decoder.decodeStringForKey("x\(i)", orElse: "")
            parsed.append(MishutkaEditHistoryEntry(timestamp: timestamp, text: text))
        }
        self.entries = parsed
    }

    public func encode(_ encoder: PostboxEncoder) {
        encoder.encodeInt32(Int32(self.entries.count), forKey: "c")
        for (i, entry) in self.entries.enumerated() {
            encoder.encodeInt32(entry.timestamp, forKey: "t\(i)")
            encoder.encodeString(entry.text, forKey: "x\(i)")
        }
    }
}

public extension Message {
    var editHistory: [MishutkaEditHistoryEntry] {
        for attribute in self.attributes {
            if let attribute = attribute as? EditHistoryMessageAttribute {
                return attribute.entries
            }
        }
        return []
    }
}

public enum MishutkaSettings {
    public static let hiddenChatsChangedNotification = Notification.Name("MishutkaHiddenChatsChanged")

    private static let ghostReadKey = "mishutka_ghost_read_enabled"
    private static let hideTypingKey = "mishutka_hide_typing_enabled"
    private static let hideOnlineKey = "mishutka_hide_online_enabled"
    private static let confirmCallsKey = "mishutka_confirm_calls_enabled"
    private static let editHistoryKey = "mishutka_edit_history_enabled"
    private static let saveSelfDestructKey = "mishutka_save_self_destruct_enabled"
    private static let hideSponsoredKey = "mishutka_hide_sponsored_enabled"
    private static let hiddenChatPeerIdsKey = "mishutka_hidden_chat_peer_ids"
    private static let hiddenPasscodeKey = "mishutka_hidden_passcode"
    private static let fakePasscodeKey = "mishutka_fake_passcode"

    private static let stateLock = NSLock()
    private static var _isHiddenChatsUnlocked: Bool = false
    private static var _isFakeModeActive: Bool = false

    private static func boolSetting(key: String, defaultValue: Bool) -> Bool {
        if UserDefaults.standard.object(forKey: key) == nil {
            return defaultValue
        }
        return UserDefaults.standard.bool(forKey: key)
    }

    public static var antiDeleteEnabled: Bool {
        get { return MishutkaAntiDeleteSettings.isEnabled }
        set { MishutkaAntiDeleteSettings.isEnabled = newValue }
    }

    public static var ghostReadEnabled: Bool {
        get { return boolSetting(key: self.ghostReadKey, defaultValue: false) }
        set { UserDefaults.standard.set(newValue, forKey: self.ghostReadKey) }
    }

    public static var hideTypingEnabled: Bool {
        get { return boolSetting(key: self.hideTypingKey, defaultValue: false) }
        set { UserDefaults.standard.set(newValue, forKey: self.hideTypingKey) }
    }

    public static var hideOnlineEnabled: Bool {
        get { return boolSetting(key: self.hideOnlineKey, defaultValue: false) }
        set { UserDefaults.standard.set(newValue, forKey: self.hideOnlineKey) }
    }

    public static var confirmCallsEnabled: Bool {
        get { return boolSetting(key: self.confirmCallsKey, defaultValue: false) }
        set { UserDefaults.standard.set(newValue, forKey: self.confirmCallsKey) }
    }

    public static var editHistoryEnabled: Bool {
        get { return boolSetting(key: self.editHistoryKey, defaultValue: true) }
        set { UserDefaults.standard.set(newValue, forKey: self.editHistoryKey) }
    }

    public static var saveSelfDestructEnabled: Bool {
        get { return boolSetting(key: self.saveSelfDestructKey, defaultValue: true) }
        set { UserDefaults.standard.set(newValue, forKey: self.saveSelfDestructKey) }
    }

    public static var hideSponsoredEnabled: Bool {
        get { return boolSetting(key: self.hideSponsoredKey, defaultValue: true) }
        set { UserDefaults.standard.set(newValue, forKey: self.hideSponsoredKey) }
    }

    public static var hiddenPasscode: String? {
        get {
            let value = UserDefaults.standard.string(forKey: self.hiddenPasscodeKey)
            return (value?.isEmpty == false) ? value : nil
        }
        set {
            if let value = newValue, !value.isEmpty {
                UserDefaults.standard.set(value, forKey: self.hiddenPasscodeKey)
            } else {
                UserDefaults.standard.removeObject(forKey: self.hiddenPasscodeKey)
            }
        }
    }

    public static var fakePasscode: String? {
        get {
            let value = UserDefaults.standard.string(forKey: self.fakePasscodeKey)
            return (value?.isEmpty == false) ? value : nil
        }
        set {
            if let value = newValue, !value.isEmpty {
                UserDefaults.standard.set(value, forKey: self.fakePasscodeKey)
            } else {
                UserDefaults.standard.removeObject(forKey: self.fakePasscodeKey)
            }
        }
    }

    public static var isHiddenChatsUnlocked: Bool {
        get {
            self.stateLock.lock()
            defer { self.stateLock.unlock() }
            return self._isHiddenChatsUnlocked && !self._isFakeModeActive
        }
        set {
            self.stateLock.lock()
            self._isHiddenChatsUnlocked = newValue
            if newValue {
                self._isFakeModeActive = false
            }
            self.stateLock.unlock()
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: self.hiddenChatsChangedNotification, object: nil)
            }
        }
    }

    public static var isFakeModeActive: Bool {
        get {
            self.stateLock.lock()
            defer { self.stateLock.unlock() }
            return self._isFakeModeActive
        }
        set {
            self.stateLock.lock()
            self._isFakeModeActive = newValue
            if newValue {
                self._isHiddenChatsUnlocked = false
            }
            self.stateLock.unlock()
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: self.hiddenChatsChangedNotification, object: nil)
            }
        }
    }

    public static var hiddenChatPeerIds: Set<Int64> {
        get {
            let raw = UserDefaults.standard.array(forKey: self.hiddenChatPeerIdsKey) as? [NSNumber] ?? []
            return Set(raw.map { $0.int64Value })
        }
        set {
            let array = Array(newValue).map { NSNumber(value: $0) }
            UserDefaults.standard.set(array, forKey: self.hiddenChatPeerIdsKey)
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: self.hiddenChatsChangedNotification, object: nil)
            }
        }
    }

    public static func isChatHidden(_ peerId: PeerId) -> Bool {
        return self.hiddenChatPeerIds.contains(peerId.toInt64())
    }

    public static func shouldFilterChatFromList(_ peerId: PeerId) -> Bool {
        return self.isChatHidden(peerId) && !self.isHiddenChatsUnlocked
    }

    public static func toggleChatHidden(_ peerId: PeerId) {
        var ids = self.hiddenChatPeerIds
        let raw = peerId.toInt64()
        if ids.contains(raw) {
            ids.remove(raw)
        } else {
            ids.insert(raw)
        }
        self.hiddenChatPeerIds = ids
    }

    public static func clearAllHiddenChats() {
        self.hiddenChatPeerIds = []
    }
}
