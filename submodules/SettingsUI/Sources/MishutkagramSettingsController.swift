import Foundation
import UIKit
import Display
import SwiftSignalKit
import TelegramCore
import TelegramPresentationData
import ItemListUI
import PresentationDataUtils
import AccountContext

private final class MishutkagramSettingsControllerArguments {
    let toggleSaveDeletedMessages: (Bool) -> Void

    init(
        toggleSaveDeletedMessages: @escaping (Bool) -> Void
    ) {
        self.toggleSaveDeletedMessages = toggleSaveDeletedMessages
    }
}

private enum MishutkagramSettingsSection: Int32 {
    case messages
}

private struct MishutkagramSettingsState: Equatable {
    var saveDeletedMessages: Bool
}

private enum MishutkagramSettingsEntry: ItemListNodeEntry {
    case messagesHeader(String)
    case saveDeletedMessages(String, Bool)
    case saveDeletedMessagesInfo(String)

    var section: ItemListSectionId {
        switch self {
        case .messagesHeader, .saveDeletedMessages, .saveDeletedMessagesInfo:
            return MishutkagramSettingsSection.messages.rawValue
        }
    }

    var stableId: Int32 {
        switch self {
        case .messagesHeader:
            return 0
        case .saveDeletedMessages:
            return 1
        case .saveDeletedMessagesInfo:
            return 2
        }
    }

    static func <(lhs: MishutkagramSettingsEntry, rhs: MishutkagramSettingsEntry) -> Bool {
        return lhs.stableId < rhs.stableId
    }

    func item(presentationData: ItemListPresentationData, arguments: Any) -> ListViewItem {
        let arguments = arguments as! MishutkagramSettingsControllerArguments
        switch self {
        case let .messagesHeader(text):
            return ItemListSectionHeaderItem(presentationData: presentationData, text: text, sectionId: self.section)
        case let .saveDeletedMessages(title, value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: title, value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.toggleSaveDeletedMessages(value)
            })
        case let .saveDeletedMessagesInfo(text):
            return ItemListTextItem(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        }
    }
}

private func mishutkagramSettingsControllerEntries(
    presentationData: PresentationData,
    state: MishutkagramSettingsState
) -> [MishutkagramSettingsEntry] {
    var entries: [MishutkagramSettingsEntry] = []

    let isRussian = presentationData.strings.Settings_Title == "Настройки"
    entries.append(.messagesHeader(isRussian ? "СООБЩЕНИЯ" : "MESSAGES"))
    entries.append(.saveDeletedMessages(
        isRussian ? "Смотреть удалённые сообщения" : "Save Deleted Messages",
        state.saveDeletedMessages
    ))
    entries.append(.saveDeletedMessagesInfo(
        isRussian
            ? "Автоматически сохраняет сообщения и медиа из кэша, удалённые собеседником, и помечает их значком 🗑."
            : "Automatically keeps messages and cached media deleted by others and marks them with 🗑."
    ))

    return entries
}

public func mishutkagramSettingsController(context: AccountContext) -> ViewController {
    let statePromise = ValuePromise(MishutkagramSettingsState(
        saveDeletedMessages: MishutkaAntiDeleteSettings.isEnabled
    ), ignoreRepeated: true)

    let arguments = MishutkagramSettingsControllerArguments(
        toggleSaveDeletedMessages: { value in
            MishutkaAntiDeleteSettings.isEnabled = value
            statePromise.set(MishutkagramSettingsState(
                saveDeletedMessages: value
            ))
        }
    )

    let signal = combineLatest(queue: .mainQueue(),
        context.sharedContext.presentationData,
        statePromise.get()
    )
    |> map { presentationData, state -> (ItemListControllerState, (ItemListNodeState, Any)) in
        let controllerState = ItemListControllerState(
            presentationData: ItemListPresentationData(presentationData),
            title: .text("Mishutkagram"),
            leftNavigationButton: nil,
            rightNavigationButton: nil,
            backNavigationButton: ItemListBackButton(title: presentationData.strings.Common_Back)
        )
        let listState = ItemListNodeState(
            presentationData: ItemListPresentationData(presentationData),
            entries: mishutkagramSettingsControllerEntries(
                presentationData: presentationData,
                state: state
            ),
            style: .blocks,
            animateChanges: true
        )
        return (controllerState, (listState, arguments))
    }

    return ItemListController(context: context, state: signal)
}
