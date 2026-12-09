.pragma library

function makeId() {
    return Date.now().toString(36) + "-" + Math.random().toString(36).slice(2, 8)
}

function asArray(tasks) {
    return Array.isArray(tasks) ? tasks : []
}

function add(tasks, title) {
    const clean = String(title || "").trim()
    if (!clean)
        return asArray(tasks)
    const next = asArray(tasks).slice()
    next.unshift({
        id: makeId(),
        title: clean,
        done: false,
        createdAt: Date.now()
    })
    return next
}

function toggle(tasks, id, done) {
    return asArray(tasks).map(function(task) {
        if (task.id !== id)
            return task
        return Object.assign({}, task, { done: done })
    })
}

function remove(tasks, id) {
    return asArray(tasks).filter(function(task) {
        return task.id !== id
    })
}

function completeAll(tasks) {
    return asArray(tasks).map(function(task) {
        if (task.done)
            return task
        return Object.assign({}, task, { done: true })
    })
}

function pendingCount(tasks) {
    let count = 0
    const list = asArray(tasks)
    for (let i = 0; i < list.length; i++) {
        if (!list[i].done)
            count++
    }
    return count
}

function visible(tasks, showCompleted) {
    const list = asArray(tasks)
    const pending = []
    const done = []
    for (let i = 0; i < list.length; i++) {
        if (list[i].done)
            done.push(list[i])
        else
            pending.push(list[i])
    }
    if (showCompleted === false)
        return pending
    return pending.concat(done)
}
