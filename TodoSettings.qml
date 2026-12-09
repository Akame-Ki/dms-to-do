import QtQuick
import qs.Common
import qs.Widgets
import qs.Modules.Plugins

PluginSettings {
    id: root
    pluginId: "dmsToDo"

    StyledText {
        width: parent.width
        text: "To-Do"
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.surfaceText
    }

    StyledText {
        width: parent.width
        text: "Tasks available from the bar and from the launcher (Super+Space)."
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
        wrapMode: Text.WordWrap
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Theme.outline
        opacity: 0.3
    }

    StringSetting {
        settingKey: "trigger"
        label: "Launcher trigger"
        description: "Keyword to type in the launcher before a task title. Example: “todo buy bread”."
        placeholder: "todo"
        defaultValue: "todo"
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Theme.outline
        opacity: 0.3
    }

    ToggleSetting {
        settingKey: "showCompleted"
        label: "Show completed tasks"
        description: "Completed tasks stay visible, struck through, at the bottom of the list."
        defaultValue: true
    }

    ToggleSetting {
        settingKey: "confirmClearAll"
        label: "Confirm delete all"
        description: "Ask for confirmation before deleting all tasks from the bar."
        defaultValue: true
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Theme.outline
        opacity: 0.3
    }

    StyledText {
        width: parent.width
        text: "Usage"
        font.pixelSize: Theme.fontSizeMedium
        font.weight: Font.Medium
        color: Theme.surfaceText
    }

    Column {
        width: parent.width
        spacing: Theme.spacingXS
        leftPadding: Theme.spacingM
        bottomPadding: Theme.spacingL

        Repeater {
            model: [
                "Bar: click the checklist icon to open the list.",
                "Launcher: type “todo” to see your tasks.",
                "Launcher: type “todo buy bread”, then press Enter to add it.",
                "Launcher: select a task to complete or reopen it.",
                "Launcher: right-click a task to delete it.",
                "Bulk actions: “todo”, then “Complete all” or “Delete all”."
            ]

            StyledText {
                required property string modelData
                width: parent.width
                text: "• " + modelData
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.surfaceVariantText
                wrapMode: Text.WordWrap
            }
        }
    }
}
