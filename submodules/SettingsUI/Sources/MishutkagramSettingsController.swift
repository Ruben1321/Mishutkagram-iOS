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
    let toggleGhostRead: (Bool) -> Void
    let toggleHideTyping: (Bool) -> Void
    let toggleHideOnline: (Bool) -> Void
    let toggleConfirmCalls: (Bool) -> Void
    let toggleSaveDeletedMessages: (Bool) -> Void
    let toggleEditHistory: (Bool) -> Void
    let toggleSaveSelfDestruct: (Bool) -> Void
    let toggleHideSponsored: (Bool) -> Void
    let toggleHiddenChatsUnlock: () -> Void
    let setHiddenPasscode: () -> Void
    let setFakePasscode: () -> Void
    let unhideAllChats: () -> Void

    init(
        toggleGhostRead: @escaping (Bool) -> Void,
        toggleHideTyping: @escaping (Bool) -> Void,
        toggleHideOnline: @escaping (Bool) -> Void,
        toggleConfirmCalls: @escaping (Bool) -> Void,
        toggleSaveDeletedMessages: @escaping (Bool) -> Void,
        toggleEditHistory: @escaping (Bool) -> Void,
        toggleSaveSelfDestruct: @escaping (Bool) -> Void,
        toggleHideSponsored: @escaping (Bool) -> Void,
        toggleHiddenChatsUnlock: @escaping () -> Void,
        setHiddenPasscode: @escaping () -> Void,
        setFakePasscode: @escaping () -> Void,
        unhideAllChats: @escaping () -> Void
    ) {
        self.toggleGhostRead = toggleGhostRead
        self.toggleHideTyping = toggleHideTyping
        self.toggleHideOnline = toggleHideOnline
        self.toggleConfirmCalls = toggleConfirmCalls
        self.toggleSaveDeletedMessages = toggleSaveDeletedMessages
        self.toggleEditHistory = toggleEditHistory
        self.toggleSaveSelfDestruct = toggleSaveSelfDestruct
        self.toggleHideSponsored = toggleHideSponsored
        self.toggleHiddenChatsUnlock = toggleHiddenChatsUnlock
        self.setHiddenPasscode = setHiddenPasscode
        self.setFakePasscode = setFakePasscode
        self.unhideAllChats = unhideAllChats
    }
}

private enum MishutkagramSettingsSection: Int32 {
    case ghost
    case messages
    case hiddenChats
}

private struct MishutkagramSettingsState: Equatable {
    var ghostRead: Bool
    var hideTyping: Bool
    var hideOnline: Bool
    var confirmCalls: Bool
    var saveDeletedMessages: Bool
    var editHistory: Bool
    var saveSelfDestruct: Bool
    var hideSponsored: Bool
    var hiddenCount: Int
    var isHiddenUnlocked: Bool
    var hasHiddenPasscode: Bool
    var hasFakePasscode: Bool
}

private enum MishutkagramSettingsEntry: ItemListNodeEntry {
    case ghostHeader(String)
    case ghostRead(String, Bool)
    case hideTyping(String, Bool)
    case hideOnline(String, Bool)
    case confirmCalls(String, Bool)
    case ghostInfo(String)

    case messagesHeader(String)
    case saveDeletedMessages(String, Bool)
    case editHistory(String, Bool)
    case saveSelfDestruct(String, Bool)
    case hideSponsored(String, Bool)
    case messagesInfo(String)

    case hiddenHeader(String)
    case hiddenToggleUnlock(String, String)
    case hiddenSetPasscode(String, String)
    case hiddenSetFakePasscode(String, String)
    case hiddenUnhideAll(String)
    case hiddenInfo(String)

    var section: ItemListSectionId {
        switch self {
        case .ghostHeader, .ghostRead, .hideTyping, .hideOnline, .confirmCalls, .ghostInfo:
            return MishutkagramSettingsSection.ghost.rawValue
        case .messagesHeader, .saveDeletedMessages, .editHistory, .saveSelfDestruct, .hideSponsored, .messagesInfo:
            return MishutkagramSettingsSection.messages.rawValue
        case .hiddenHeader, .hiddenToggleUnlock, .hiddenSetPasscode, .hiddenSetFakePasscode, .hiddenUnhideAll, .hiddenInfo:
            return MishutkagramSettingsSection.hiddenChats.rawValue
        }
    }

    var stableId: Int32 {
        switch self {
        case .ghostHeader: return 0
        case .ghostRead: return 1
        case .hideTyping: return 2
        case .hideOnline: return 3
        case .confirmCalls: return 4
        case .ghostInfo: return 5
        case .messagesHeader: return 10
        case .saveDeletedMessages: return 11
        case .editHistory: return 12
        case .saveSelfDestruct: return 13
        case .hideSponsored: return 14
        case .messagesInfo: return 15
        case .hiddenHeader: return 20
        case .hiddenToggleUnlock: return 21
        case .hiddenSetPasscode: return 22
        case .hiddenSetFakePasscode: return 23
        case .hiddenUnhideAll: return 24
        case .hiddenInfo: return 25
        }
    }

    static func <(lhs: MishutkagramSettingsEntry, rhs: MishutkagramSettingsEntry) -> Bool {
        return lhs.stableId < rhs.stableId
    }

    func item(presentationData: ItemListPresentationData, arguments: Any) -> ListViewItem {
        let arguments = arguments as! MishutkagramSettingsControllerArguments
        switch self {
        case let .ghostHeader(text), let .messagesHeader(text), let .hiddenHeader(text):
            return ItemListSectionHeaderItem(presentationData: presentationData, text: text, sectionId: self.section)
        case let .ghostRead(title, value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: title, value: value, sectionId: self.section, style: .blocks, updated: { arguments.toggleGhostRead($0) })
        case let .hideTyping(title, value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: title, value: value, sectionId: self.section, style: .blocks, updated: { arguments.toggleHideTyping($0) })
        case let .hideOnline(title, value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: title, value: value, sectionId: self.section, style: .blocks, updated: { arguments.toggleHideOnline($0) })
        case let .confirmCalls(title, value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: title, value: value, sectionId: self.section, style: .blocks, updated: { arguments.toggleConfirmCalls($0) })
        case let .saveDeletedMessages(title, value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: title, value: value, sectionId: self.section, style: .blocks, updated: { arguments.toggleSaveDeletedMessages($0) })
        case let .editHistory(title, value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: title, value: value, sectionId: self.section, style: .blocks, updated: { arguments.toggleEditHistory($0) })
        case let .saveSelfDestruct(title, value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: title, value: value, sectionId: self.section, style: .blocks, updated: { arguments.toggleSaveSelfDestruct($0) })
        case let .hideSponsored(title, value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: title, value: value, sectionId: self.section, style: .blocks, updated: { arguments.toggleHideSponsored($0) })
        case let .hiddenToggleUnlock(title, label):
            return ItemListDisclosureItem(presentationData: presentationData, systemStyle: .glass, title: title, label: label, sectionId: self.section, style: .blocks, action: { arguments.toggleHiddenChatsUnlock() })
        case let .hiddenSetPasscode(title, label):
            return ItemListDisclosureItem(presentationData: presentationData, systemStyle: .glass, title: title, label: label, sectionId: self.section, style: .blocks, action: { arguments.setHiddenPasscode() })
        case let .hiddenSetFakePasscode(title, label):
            return ItemListDisclosureItem(presentationData: presentationData, systemStyle: .glass, title: title, label: label, sectionId: self.section, style: .blocks, action: { arguments.setFakePasscode() })
        case let .hiddenUnhideAll(title):
            return ItemListActionItem(presentationData: presentationData, systemStyle: .glass, title: title, kind: .destructive, alignment: .natural, sectionId: self.section, style: .blocks, action: { arguments.unhideAllChats() })
        case let .ghostInfo(text), let .messagesInfo(text), let .hiddenInfo(text):
            return ItemListTextItem(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        }
    }
}

private func mishutkagramSettingsControllerEntries(
    presentationData: PresentationData,
    state: MishutkagramSettingsState
) -> [MishutkagramSettingsEntry] {
    var entries: [MishutkagramSettingsEntry] = []

    entries.append(.ghostHeader("ПРИВАТНОСТЬ (GHOST MODE)"))
    entries.append(.ghostRead("Не читать сообщения", state.ghostRead))
    entries.append(.hideTyping("Скрывать «печатает…»", state.hideTyping))
    entries.append(.hideOnline("Всегда оффлайн", state.hideOnline))
    entries.append(.confirmCalls("Подтверждение звонка", state.confirmCalls))
    entries.append(.ghostInfo("В режиме призрака просмотр чата не отправляет галочки прочтения, не показывает набор текста и статус «в сети»."))

    entries.append(.messagesHeader("СООБЩЕНИЯ И МЕДИА"))
    entries.append(.saveDeletedMessages("Смотреть удалённые сообщения", state.saveDeletedMessages))
    entries.append(.editHistory("История редактирования (✏️)", state.editHistory))
    entries.append(.saveSelfDestruct("Сохранять таймерные фото/видео", state.saveSelfDestruct))
    entries.append(.hideSponsored("Отключить рекламу в каналах", state.hideSponsored))
    entries.append(.messagesInfo("Удалённые сообщения помечаются 🗑, отредактированные — ✏️ (история доступна в меню сообщения). Таймерные фото/видео не исчезают после просмотра."))

    entries.append(.hiddenHeader("СКРЫТЫЕ ЧАТЫ И ВТОРОЕ ДНО"))
    entries.append(.hiddenToggleUnlock(
        state.isHiddenUnlocked ? "Скрыть чаты обратно" : "Показать скрытые чаты",
        "\(state.hiddenCount)"
    ))
    entries.append(.hiddenSetPasscode(
        "Пароль скрытых чатов",
        state.hasHiddenPasscode ? "Задан" : "Не задан"
    ))
    entries.append(.hiddenSetFakePasscode(
        "Фейк-пароль (Второе дно)",
        state.hasFakePasscode ? "Задан" : "Не задан"
    ))
    if state.hiddenCount > 0 && state.isHiddenUnlocked {
        entries.append(.hiddenUnhideAll("Вернуть все скрытые чаты в список"))
    }
    entries.append(.hiddenInfo("Удерживайте любой чат в списке → «Скрыть чат». При вводе фейк-пароля (на экране блокировки или здесь) скрытые чаты остаются невидимыми."))

    return entries
}

private func currentMishutkaState() -> MishutkagramSettingsState {
    return MishutkagramSettingsState(
        ghostRead: MishutkaSettings.ghostReadEnabled,
        hideTyping: MishutkaSettings.hideTypingEnabled,
        hideOnline: MishutkaSettings.hideOnlineEnabled,
        confirmCalls: MishutkaSettings.confirmCallsEnabled,
        saveDeletedMessages: MishutkaSettings.antiDeleteEnabled,
        editHistory: MishutkaSettings.editHistoryEnabled,
        saveSelfDestruct: MishutkaSettings.saveSelfDestructEnabled,
        hideSponsored: MishutkaSettings.hideSponsoredEnabled,
        hiddenCount: MishutkaSettings.hiddenChatPeerIds.count,
        isHiddenUnlocked: MishutkaSettings.isHiddenChatsUnlocked,
        hasHiddenPasscode: MishutkagramSettingsHelper.hasHiddenPasscode,
        hasFakePasscode: MishutkagramSettingsHelper.hasFakePasscode
    )
}

private enum MishutkagramSettingsHelper {
    static var hasHiddenPasscode: Bool { return MishutkaSettings.hiddenPasscode != nil }
    static var hasFakePasscode: Bool { return MishutkaSettings.fakePasscode != nil }
}

private func presentPasscodeInputAlert(
    controller: ViewController?,
    title: String,
    message: String,
    allowClear: Bool,
    completion: @escaping (String?) -> Void
) {
    guard let controller else { return }
    let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
    alert.addTextField { textField in
        textField.isSecureTextEntry = true
        textField.keyboardType = .numberPad
        textField.placeholder = "Введите код"
    }
    alert.addAction(UIAlertAction(title: "Отмена", style: .cancel, handler: nil))
    if allowClear {
        alert.addAction(UIAlertAction(title: "Удалить пароль", style: .destructive, handler: { _ in
            completion("")
        }))
    }
    alert.addAction(UIAlertAction(title: "Готово", style: .default, handler: { _ in
        completion(alert.textFields?.first?.text)
    }))
    controller.present(alert, animated: true, completion: nil)
}

public func mishutkagramSettingsController(context: AccountContext) -> ViewController {
    let statePromise = ValuePromise(currentMishutkaState(), ignoreRepeated: true)
    var controllerRef: ViewController?

    let refreshState: () -> Void = {
        statePromise.set(currentMishutkaState())
    }

    let arguments = MishutkagramSettingsControllerArguments(
        toggleGhostRead: { value in
            MishutkaSettings.ghostReadEnabled = value
            refreshState()
        },
        toggleHideTyping: { value in
            MishutkaSettings.hideTypingEnabled = value
            refreshState()
        },
        toggleHideOnline: { value in
            MishutkaSettings.hideOnlineEnabled = value
            refreshState()
        },
        toggleConfirmCalls: { value in
            MishutkaSettings.confirmCallsEnabled = value
            refreshState()
        },
        toggleSaveDeletedMessages: { value in
            MishutkaSettings.antiDeleteEnabled = value
            refreshState()
        },
        toggleEditHistory: { value in
            MishutkaSettings.editHistoryEnabled = value
            refreshState()
        },
        toggleSaveSelfDestruct: { value in
            MishutkaSettings.saveSelfDestructEnabled = value
            refreshState()
        },
        toggleHideSponsored: { value in
            MishutkaSettings.hideSponsoredEnabled = value
            refreshState()
        },
        toggleHiddenChatsUnlock: {
            if MishutkaSettings.isHiddenChatsUnlocked {
                MishutkaSettings.isHiddenChatsUnlocked = false
                refreshState()
                return
            }
            if let realCode = MishutkaSettings.hiddenPasscode {
                presentPasscodeInputAlert(
                    controller: controllerRef,
                    title: "Скрытые чаты",
                    message: "Введите пароль для показа скрытых чатов",
                    allowClear: false
                ) { input in
                    guard let input else { return }
                    if let fake = MishutkaSettings.fakePasscode, input == fake {
                        MishutkaSettings.isFakeModeActive = true
                        refreshState()
                    } else if input == realCode {
                        MishutkaSettings.isFakeModeActive = false
                        MishutkaSettings.isHiddenChatsUnlocked = true
                        refreshState()
                    }
                }
            } else {
                MishutkaSettings.isFakeModeActive = false
                MishutkaSettings.isHiddenChatsUnlocked = true
                refreshState()
            }
        },
        setHiddenPasscode: {
            presentPasscodeInputAlert(
                controller: controllerRef,
                title: "Пароль скрытых чатов",
                message: "Задайте код для открытия скрытых чатов",
                allowClear: MishutkaSettings.hiddenPasscode != nil
            ) { input in
                guard let input else { return }
                MishutkaSettings.hiddenPasscode = input.isEmpty ? nil : input
                refreshState()
            }
        },
        setFakePasscode: {
            presentPasscodeInputAlert(
                controller: controllerRef,
                title: "Фейк-пароль (Второе дно)",
                message: "При вводе этого кода скрытые чаты останутся невидимыми",
                allowClear: MishutkaSettings.fakePasscode != nil
            ) { input in
                guard let input else { return }
                MishutkaSettings.fakePasscode = input.isEmpty ? nil : input
                refreshState()
            }
        },
        unhideAllChats: {
            MishutkaSettings.clearAllHiddenChats()
            refreshState()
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
            style: .blocks
        )
        return (controllerState, (listState, arguments))
    }

    let controller = ItemListController(context: context, state: signal)
    controllerRef = controller
    return controller
}
