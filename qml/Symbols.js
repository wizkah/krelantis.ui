.pragma library

// Outline paths on a 24 x 24 grid. Coordinates stay inside 2 to 22 so round caps are not clipped.
var paths = Object.freeze({
    add: "M12 5v14M5 12h14",
    assistant: "M10 5C10.8 9 12.2 10.5 16 11.3C12.2 12.1 10.8 13.6 10 17.6C9.2 13.6 7.8 12.1 4 11.3C7.8 10.5 9.2 9 10 5ZM18.5 3v4M16.5 5h4M18.5 17v4M16.5 19h4",
    back: "M15 5l-7 7l7 7",
    book: "M12 6C9 4 6 4 3 5v14c3 -1 6 -1 9 1c3 -2 6 -2 9 -1V5c-3 -1 -6 -1 -9 1ZM12 6v14",
    calendar: "M4 6h16v14H4ZM4 10h16M8 3v4M16 3v4",
    check: "M5 12.5l4.5 4.5L19 7.5",
    clock: "M3.5 12a8.5 8.5 0 1 0 17 0a8.5 8.5 0 1 0 -17 0M12 7v5l3 2",
    close: "M6 6l12 12M18 6L6 18",
    "delete": "M4 7h16M9 7V4h6v3M6 7l1 13h10l1 -13M10 11v5M14 11v5",
    edit: "M4 20h4L20 8l-4 -4L4 16Z",
    forward: "M9 5l7 7l-7 7",
    history: "M4 12a8 8 0 1 0 3 -6.2L4 8M4 4v4h4M12 8v4l3 2",
    home: "M3 11L12 4l9 7M6 9.5V20h12V9.5M10 20v-6h4v6",
    list: "M8 6h12M8 12h12M8 18h12M4 6h0.1M4 12h0.1M4 18h0.1",
    more: "M6 12h0.1M12 12h0.1M18 12h0.1",
    offline: "M4 9c5 -4 11 -4 16 0M7.5 13c3 -2 6 -2 9 0M12 17.5v0.1M4 20L20 4",
    pause: "M8 5v14M16 5v14",
    play: "M7 4.5v15l12 -7.5Z",
    remove: "M5 12h14",
    search: "M4 10.5a6.5 6.5 0 1 0 13 0a6.5 6.5 0 1 0 -13 0M15.5 15.5l5 5",
    settings: "M4 7h9M17 7h3M4 17h3M11 17h9M13 4.5h4v5h-4ZM7 14.5h4v5H7Z",
    star: "M12 3L14.8 8.7L21 9.6L16.5 14L17.6 20.2L12 17.3L6.4 20.2L7.5 14L3 9.6L9.2 8.7Z",
    swap: "M4 8h14l-4 -4M20 16H6l4 4",
    timer: "M4.5 13a7.5 7.5 0 1 0 15 0a7.5 7.5 0 1 0 -15 0M12 9v4M9.5 2.5h5",
    warning: "M12 4L2.5 20h19ZM12 10v5M12 17.5v0.1"
})
var names = Object.freeze(Object.keys(paths))

function pathFor(name) {
    return Object.prototype.hasOwnProperty.call(paths, name) ? paths[name] : ""
}
