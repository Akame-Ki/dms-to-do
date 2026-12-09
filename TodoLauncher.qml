import QtQuick
import Quickshell
import qs.Services
import "Tasks.js" as Tasks

QtObject {
    id: root

    property var pluginService: null
    property string pluginId: "dmsToDo"
    property string trigger: "todo"
    property var tasks: []

    signal itemsChanged

    function loadTasks() {
        if (!pluginService) {
            tasks = []
            return
        }
        const saved = pluginService.loadPluginState(pluginId, "tasks", [])
        tasks = Array.isArray(saved) ? saved : []
    }

    function saveTasks(next) {
        tasks = next
        if (pluginService)
            pluginService.savePluginState(pluginId, "tasks", next)
    }

    function addTask(title) {
        const clean = String(title || "").trim()
        if (!clean)
            return false
        const exists = tasks.some(function(task) {
            return !task.done && String(task.title).toLowerCase() === clean.toLowerCase()
        })
        if (exists) {
            showToast("This task is already in the list")
            return false
        }
        saveTasks(Tasks.add(tasks, clean))
        showToast("Task added: " + clean)
        return true
    }

    function toggleTask(id) {
        const task = tasks.find(function(entry) {
            return entry.id === id
        })
        if (!task)
            return
        saveTasks(Tasks.toggle(tasks, id, !task.done))
        showToast(task.done ? "Task reopened" : "Task completed")
    }

    function removeTask(id) {
        saveTasks(Tasks.remove(tasks, id))
        showToast("Task deleted")
    }

    function completeAll() {
        if (Tasks.pendingCount(tasks) === 0)
            return
        saveTasks(Tasks.completeAll(tasks))
        showToast("All tasks completed")
    }

    function clearAll() {
        if (tasks.length === 0)
            return
        saveTasks([])
        showToast("All tasks deleted")
    }

    function getItems(query) {
        loadTasks()

        const q = String(query || "").trim()
        const lower = q.toLowerCase()
        const items = []

        if (q.length > 0) {
            items.push({
                name: "Add “" + q + "”",
                icon: "material:add_task",
                comment: "Create a new task",
                action: "add:" + q,
                categories: ["To-Do"]
            })
        }

        const shown = Tasks.visible(tasks, true).filter(function(task) {
            return lower.length === 0 || String(task.title).toLowerCase().includes(lower)
        })

        for (let i = 0; i < Math.min(shown.length, 30); i++) {
            const task = shown[i]
            items.push({
                name: task.title,
                icon: task.done ? "material:check_box" : "material:check_box_outline_blank",
                comment: task.done
                    ? "Done · select to reopen · right-click to delete"
                    : "Pending · select to complete · right-click to delete",
                action: "toggle:" + task.id,
                categories: ["To-Do"]
            })
        }

        if (lower.length === 0) {
            const pending = Tasks.pendingCount(tasks)
            if (pending > 0) {
                items.push({
                    name: "Complete all (" + pending + ")",
                    icon: "material:done_all",
                    comment: "Mark all tasks as completed",
                    action: "completeAll:",
                    categories: ["To-Do"]
                })
            }
            if (tasks.length > 0) {
                items.push({
                    name: "Delete all (" + tasks.length + ")",
                    icon: "material:delete_sweep",
                    comment: "Permanently delete all tasks",
                    action: "clearAll:",
                    categories: ["To-Do"]
                })
            }
        }

        return items
    }

    function executeItem(item) {
        if (!item || !item.action)
            return

        const idx = item.action.indexOf(":")
        const type = idx >= 0 ? item.action.substring(0, idx) : item.action
        const data = idx >= 0 ? item.action.substring(idx + 1) : ""

        switch (type) {
        case "add":
            addTask(data)
            break
        case "toggle":
            toggleTask(data)
            break
        case "remove":
            removeTask(data)
            break
        case "completeAll":
            completeAll()
            break
        case "clearAll":
            clearAll()
            break
        default:
            showToast("Unknown action: " + type)
        }

        itemsChanged()
    }

    function getContextMenuActions(item) {
        if (!item || !item.action)
            return []

        const idx = item.action.indexOf(":")
        const type = idx >= 0 ? item.action.substring(0, idx) : item.action
        const data = idx >= 0 ? item.action.substring(idx + 1) : ""

        if (type !== "toggle")
            return []

        const task = tasks.find(function(entry) {
            return entry.id === data
        })
        if (!task)
            return []

        return [
            {
                icon: task.done ? "undo" : "check",
                text: task.done ? "Reopen" : "Complete",
                action: function() {
                    root.toggleTask(data)
                    root.itemsChanged()
                }
            },
            {
                icon: "delete",
                text: "Delete",
                action: function() {
                    root.removeTask(data)
                    root.itemsChanged()
                }
            }
        ]
    }

    function showToast(message) {
        if (typeof ToastService !== "undefined")
            ToastService.showInfo("To-Do", message)
    }

    Component.onCompleted: {
        if (!pluginService)
            return
        trigger = pluginService.loadPluginData(pluginId, "trigger", "todo")
        loadTasks()
    }

    property Connections stateWatcher: Connections {
        target: root.pluginService
        function onPluginStateChanged(changedId) {
            if (changedId === root.pluginId) {
                root.loadTasks()
                root.itemsChanged()
            }
        }
    }

    onTriggerChanged: {
        if (!pluginService)
            return
        pluginService.savePluginData(pluginId, "trigger", trigger)
    }
}
