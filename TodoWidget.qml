import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets as DCommon
import qs.Modules.Plugins
import "Tasks.js" as Tasks

PluginComponent {
    id: root

    property var tasks: []
    property bool confirmingClear: false

    readonly property bool showCompleted: pluginData.showCompleted !== undefined ? pluginData.showCompleted : true
    readonly property bool confirmClearAll: pluginData.confirmClearAll !== undefined ? pluginData.confirmClearAll : true
    readonly property var visibleTasks: Tasks.visible(tasks, showCompleted)
    readonly property int pending: Tasks.pendingCount(tasks)

    function loadTasks() {
        if (!pluginService || !pluginId)
            return
        const saved = pluginService.loadPluginState(pluginId, "tasks", [])
        tasks = Array.isArray(saved) ? saved : []
    }

    function commit(next) {
        tasks = next
        if (pluginService && pluginId)
            pluginService.savePluginState(pluginId, "tasks", next)
    }

    function addTask(text) {
        const clean = String(text || "").trim()
        if (!clean)
            return false
        const exists = tasks.some(function(task) {
            return !task.done && String(task.title).toLowerCase() === clean.toLowerCase()
        })
        if (exists) {
            if (typeof ToastService !== "undefined")
                ToastService.showInfo("To-Do", "This task is already in the list")
            return false
        }
        commit(Tasks.add(tasks, clean))
        return true
    }

    function toggleTask(id, done) {
        commit(Tasks.toggle(tasks, id, done))
    }

    function deleteTask(id) {
        commit(Tasks.remove(tasks, id))
    }

    function completeAll() {
        commit(Tasks.completeAll(tasks))
    }

    function clearAll() {
        confirmingClear = false
        commit([])
    }

    Component.onCompleted: loadTasks()

    onPluginIdChanged: loadTasks()
    onPluginServiceChanged: loadTasks()

    Connections {
        target: root.pluginService
        function onPluginStateChanged(changedId) {
            if (changedId === root.pluginId)
                root.loadTasks()
        }
    }

    popoutWidth: 390
    popoutHeight: 540

    horizontalBarPill: Component {
        Row {
            id: horizontalContent
            spacing: Theme.spacingXS

            DCommon.DIcon {
                name: "checklist"
                color: Theme.primary
                size: root.iconSize
                anchors.verticalCenter: parent.verticalCenter
            }

            StyledText {
                visible: root.pending > 0
                text: String(root.pending)
                color: Theme.surfaceText
                font.pixelSize: root.textSize
                font.weight: Font.DemiBold
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    verticalBarPill: Component {
        Column {
            id: verticalContent
            spacing: 2

            DCommon.DIcon {
                name: "checklist"
                color: Theme.primary
                size: root.iconSize
                anchors.horizontalCenter: parent.horizontalCenter
            }

            StyledText {
                visible: root.pending > 0
                text: String(root.pending)
                color: Theme.surfaceText
                font.pixelSize: Theme.fontSizeSmall
                font.weight: Font.DemiBold
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }

    popoutContent: Component {
        PopoutComponent {
            headerText: "My tasks"
            detailsText: root.pending > 0
                ? root.pending + (root.pending > 1 ? " tasks remaining" : " task remaining")
                : "All done"

            ColumnLayout {
                width: parent.width
                spacing: Theme.spacingS

                ListView {
                    id: tasksList
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.min(contentHeight, 300)
                    visible: root.visibleTasks.length > 0
                    clip: true
                    spacing: Theme.spacingXS
                    boundsBehavior: Flickable.StopAtBounds
                    model: root.visibleTasks

                    delegate: StyledRect {
                        id: taskRow
                        required property var modelData
                        width: tasksList.width
                        height: 48
                        radius: Theme.cornerRadius
                        color: taskHover.hovered ? Theme.surfaceContainerHighest : Theme.surfaceContainerHigh
                        border.width: 1
                        border.color: Theme.outlineVariant

                        HoverHandler {
                            id: taskHover
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: Theme.spacingM
                            anchors.rightMargin: Theme.spacingS
                            spacing: Theme.spacingS

                            CheckBox {
                                id: doneBox
                                checked: taskRow.modelData.done
                                onToggled: root.toggleTask(taskRow.modelData.id, checked)

                                indicator: StyledRect {
                                    implicitWidth: 22
                                    implicitHeight: 22
                                    x: doneBox.leftPadding + (doneBox.availableWidth - width) / 2
                                    y: doneBox.topPadding + (doneBox.availableHeight - height) / 2
                                    radius: Theme.cornerRadiusXS
                                    color: doneBox.checked ? Theme.primary : "transparent"
                                    border.width: 2
                                    border.color: doneBox.checked ? Theme.primary : Theme.outline

                                    DCommon.DIcon {
                                        anchors.centerIn: parent
                                        name: "check"
                                        size: 15
                                        color: Theme.onPrimary
                                        visible: doneBox.checked
                                    }
                                }
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: taskRow.modelData.title
                                color: taskRow.modelData.done ? Theme.surfaceVariantText : Theme.surfaceText
                                font.pixelSize: Theme.fontSizeMedium
                                font.strikeout: taskRow.modelData.done
                                elide: Text.ElideRight
                                verticalAlignment: Text.AlignVCenter
                            }

                            StyledRect {
                                Layout.preferredWidth: 30
                                Layout.preferredHeight: 30
                                radius: width / 2
                                color: deleteMouse.containsMouse ? Theme.errorContainer : "transparent"

                                DCommon.DIcon {
                                    anchors.centerIn: parent
                                    name: "delete"
                                    size: 17
                                    color: deleteMouse.containsMouse ? Theme.onErrorContainer : Theme.surfaceVariantText
                                }

                                MouseArea {
                                    id: deleteMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    Accessible.name: "Delete task"
                                    onClicked: root.deleteTask(taskRow.modelData.id)
                                }
                            }
                        }
                    }
                }

                StyledText {
                    visible: root.visibleTasks.length === 0
                    Layout.fillWidth: true
                    Layout.topMargin: Theme.spacingM
                    Layout.bottomMargin: Theme.spacingS
                    text: root.tasks.length === 0 ? "No tasks yet." : "No pending tasks."
                    color: Theme.surfaceVariantText
                    font.pixelSize: Theme.fontSizeMedium
                    horizontalAlignment: Text.AlignHCenter
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.topMargin: Theme.spacingXS
                    height: 1
                    color: Theme.outlineVariant
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spacingS

                    DCommon.DTextField {
                        id: newTaskTitle
                        Layout.fillWidth: true
                        placeholderText: "New task…"
                        showClearButton: true
                        onAccepted: {
                            if (root.addTask(text)) {
                                clear()
                                forceActiveFocus()
                            }
                        }
                    }

                    DCommon.DIconButton {
                        iconName: "add"
                        variant: "filled"
                        size: "s"
                        iconSize: Theme.iconSizeMedium
                        tooltipText: "Add task"
                        Accessible.name: "Add task"
                        enabled: newTaskTitle.text.trim().length > 0
                        Layout.preferredWidth: Theme.fieldHeight
                        Layout.preferredHeight: Theme.fieldHeight
                        onClicked: {
                            if (root.addTask(newTaskTitle.text)) {
                                newTaskTitle.clear()
                                newTaskTitle.forceActiveFocus()
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spacingS

                    DCommon.DButton {
                        Layout.fillWidth: true
                        text: "Complete all"
                        iconName: "done_all"
                        variant: "tonal"
                        buttonHeight: Theme.buttonHeightXS
                        enabled: root.pending > 0
                        onClicked: root.completeAll()
                    }

                    DCommon.DButton {
                        Layout.fillWidth: true
                        text: "Delete all"
                        iconName: "delete_sweep"
                        variant: "tonal"
                        danger: true
                        buttonHeight: Theme.buttonHeightXS
                        enabled: root.tasks.length > 0
                        onClicked: {
                            if (root.confirmClearAll)
                                root.confirmingClear = true
                            else
                                root.clearAll()
                        }
                    }
                }

                RowLayout {
                    visible: root.confirmingClear
                    Layout.fillWidth: true
                    spacing: Theme.spacingS

                    StyledText {
                        Layout.fillWidth: true
                        text: "Delete all tasks?"
                        color: Theme.surfaceText
                        font.pixelSize: Theme.fontSizeMedium
                        wrapMode: Text.WordWrap
                    }

                    DCommon.DButton {
                        text: "Yes"
                        variant: "filled"
                        danger: true
                        buttonHeight: Theme.buttonHeightXS
                        onClicked: root.clearAll()
                    }

                    DCommon.DButton {
                        text: "No"
                        variant: "tonal"
                        buttonHeight: Theme.buttonHeightXS
                        onClicked: root.confirmingClear = false
                    }
                }
            }
        }
    }
}
