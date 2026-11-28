import Foundation
import Postbox

public class DeletedMessageAttribute: MessageAttribute {
    public let date: Int32

    public init(date: Int32) {
        self.date = date
    }

    required public init(decoder: PostboxDecoder) {
        self.date = decoder.decodeInt32ForKey("d", orElse: 0)
    }

    public func encode(_ encoder: PostboxEncoder) {
        encoder.encodeInt32(self.date, forKey: "d")
    }
}

public extension Message {
    var deletedTime: Int32? {
        for attribute in self.attributes {
            if let attribute = attribute as? DeletedMessageAttribute {
                return attribute.date
            }
        }
        return nil
    }
}

public enum MishutkaAntiDeleteSettings {
    private static let enabledKey = "mishutka_anti_delete_enabled"

    public static var isEnabled: Bool {
        get {
            if UserDefaults.standard.object(forKey: self.enabledKey) == nil {
                return true
            }
            return UserDefaults.standard.bool(forKey: self.enabledKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: self.enabledKey)
        }
    }
}

public func _internal_markMessagesAsDeleted(
    transaction: Transaction,
    ids: [MessageId],
    deletedTimestamp: Int32 = Int32(Date().timeIntervalSince1970)
) {
    for id in ids {
        guard id.namespace == Namespaces.Message.Cloud, id.peerId.namespace != Namespaces.Peer.SecretChat else {
            continue
        }
        transaction.updateMessage(id, update: { currentMessage in
            if currentMessage.attributes.contains(where: { $0 is DeletedMessageAttribute }) {
                return .skip
            }
            let storeForwardInfo = currentMessage.forwardInfo.flatMap(StoreMessageForwardInfo.init)
            var attributes = currentMessage.attributes
            attributes.append(DeletedMessageAttribute(date: deletedTimestamp))
            return .update(StoreMessage(
                id: currentMessage.id,
                customStableId: nil,
                globallyUniqueId: currentMessage.globallyUniqueId,
                groupingKey: currentMessage.groupingKey,
                threadId: currentMessage.threadId,
                timestamp: currentMessage.timestamp,
                flags: StoreMessageFlags(currentMessage.flags),
                tags: currentMessage.tags,
                globalTags: currentMessage.globalTags,
                localTags: currentMessage.localTags,
                forwardInfo: storeForwardInfo,
                authorId: currentMessage.author?.id,
                text: currentMessage.text,
                attributes: attributes,
                media: currentMessage.media
            ))
        })
    }
}
