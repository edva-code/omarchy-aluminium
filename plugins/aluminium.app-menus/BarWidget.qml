import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// macOS-style menu titles (File Edit View ... Window Help) for the focused app.
// Linux apps can't publish their real menus to the bar under Hyprland, so each
// item sends the app the standard shortcut, or runs a window action.
// ponytail: menus are picked per app *kind* from the app id (browser, terminal,
// file manager, other); add a kind here if an app needs its own menus.
BarWidget {
  id: root
  moduleName: "aluminium.app-menus"

  readonly property var toplevel: ToplevelManager.activeToplevel
  readonly property string appId: toplevel ? String(toplevel.appId || "").toLowerCase() : ""
  readonly property string kind:
      /firefox|chrom|brave|zen|vivaldi|librewolf|edge|ladybird|browser/.test(appId) ? "browser"
    : /foot|alacritty|kitty|ghostty|wezterm|terminal|claude/.test(appId) ? "terminal"
    : /folio|nautilus|thunar|dolphin|nemo|files/.test(appId) ? "files"
    : "app"
  readonly property string helper: decodeURIComponent(Qt.resolvedUrl("menu-action").toString().replace(/^file:\/\//, ""))

  property string openTitle: ""
  property Item openAnchor: null
  // The bar draws its open-popover highlight under just this title.
  readonly property Item openPanelIndicatorItem: openAnchor
  readonly property var openItems: {
    for (var i = 0; i < menus.length; i++) if (menus[i].title === openTitle) return menus[i].items
    return []
  }

  function close() { openTitle = ""; openAnchor = null }
  function openMenu(title, anchor) { openTitle = title; openAnchor = anchor }
  function trigger(item) {
    close()
    Util.execArgv(["bash", helper].concat(item.argv))
  }

  // Item builders. `sc` is the shortcut shown on the right, in Mac symbols:
  // ⌘ = Super, ⌃ = Ctrl, ⇧ = Shift, ⌥ = Alt.
  function keys(label, sc, mods, key) { return { label: label, sc: sc, argv: ["keys", mods, key] } }
  function hypr(label, sc, lua) { return { label: label, sc: sc, argv: ["dispatch", lua] } }
  function cmd(label, sc, argv) { return { label: label, sc: sc, argv: ["run"].concat(argv) } }
  readonly property var sep: ({ sep: true })

  readonly property var menus: {
    var web = kind === "browser", term = kind === "terminal", files = kind === "files"
    var closeWin = hypr("Close Window", "⌘W", "hl.dsp.window.close()")
    var fullScreen = hypr("Enter Full Screen", "⌘F", 'hl.dsp.window.fullscreen({ mode = "fullscreen" })')
    var m = []

    m.push({ title: "File", items: term
      ? [cmd("New Window", "⌘↩", ["xdg-terminal-exec"]), sep, closeWin]
      : [keys("New Window", "⌃N", "CTRL", "N")]
          .concat(web ? [keys("New Tab", "⌃T", "CTRL", "T"), keys("New Private Window", "⇧⌃P", "CTRL SHIFT", "P")] : [])
          .concat([keys("Open…", "⌃O", "CTRL", "O"), sep,
                   keys(web ? "Save Page As…" : "Save", "⌃S", "CTRL", "S"),
                   keys("Print…", "⌃P", "CTRL", "P"), sep])
          .concat(web ? [keys("Close Tab", "⌃W", "CTRL", "W")] : [])
          .concat([closeWin]) })

    m.push({ title: "Edit", items: term
      ? [keys("Copy", "⌘C", "CTRL SHIFT", "C"), keys("Paste", "⌘V", "CTRL SHIFT", "V"), sep,
         keys("Find…", "⇧⌃R", "CTRL SHIFT", "R"), sep,
         cmd("Emoji & Symbols", "⌃⌘E", ["omarchy-shell", "shell", "toggle", "omarchy.emojis"])]
      : [keys("Undo", "⌃Z", "CTRL", "Z"), keys("Redo", "⇧⌃Z", "CTRL SHIFT", "Z"), sep,
         keys("Cut", "⌘X", "CTRL", "X"), keys("Copy", "⌘C", "CTRL", "C"), keys("Paste", "⌘V", "CTRL", "V"),
         keys("Select All", "⌘A", "CTRL", "A"), sep,
         keys("Find…", "⌃F", "CTRL", "F"), sep,
         cmd("Emoji & Symbols", "⌃⌘E", ["omarchy-shell", "shell", "toggle", "omarchy.emojis"])] })

    m.push({ title: "View", items: (web ? [keys("Reload Page", "⌃R", "CTRL", "R"), sep] : [])
      .concat([keys(term ? "Bigger" : "Zoom In", "⌃+", "CTRL", "equal"),
               keys(term ? "Smaller" : "Zoom Out", "⌃−", "CTRL", "minus"),
               keys(term ? "Default Size" : "Actual Size", "⌃0", "CTRL", "0"), sep, fullScreen]) })

    if (web) {
      m.push({ title: "History", items: [
        keys("Back", "⌥←", "ALT", "Left"), keys("Forward", "⌥→", "ALT", "Right"), keys("Home", "⌥Home", "ALT", "Home"), sep,
        keys("Reopen Closed Tab", "⇧⌃T", "CTRL SHIFT", "T"), keys("Show All History", "⌃H", "CTRL", "H")] })
      m.push({ title: "Bookmarks", items: [
        keys("Bookmark This Page…", "⌃D", "CTRL", "D"), keys("Show All Bookmarks", "⇧⌃O", "CTRL SHIFT", "O"),
        keys("Bookmarks Bar", "⇧⌃B", "CTRL SHIFT", "B")] })
    }
    if (files) {
      m.push({ title: "Go", items: [
        keys("Back", "⌥←", "ALT", "Left"), keys("Forward", "⌥→", "ALT", "Right"),
        keys("Enclosing Folder", "⌥↑", "ALT", "Up"), keys("Home", "⌥Home", "ALT", "Home")] })
    }
    if (term) {
      m.push({ title: "Shell", items: [
        keys("Clear Screen", "⌃L", "CTRL", "L"), keys("Interrupt", "⌃C", "CTRL", "C")] })
    }

    m.push({ title: "Window", items: [
      cmd("Minimize", "⌘M", ["omarchy-hyprland-window-minimize"]),
      hypr("Float / Tile", "⌘T", 'hl.dsp.window.float({ action = "toggle" })'),
      cmd("Pop Out", "⌘O", ["omarchy-hyprland-window-pop"]),
      fullScreen, sep,
      hypr("Move to Previous Desktop", "", 'hl.dsp.window.move({ workspace = "r-1" })'),
      hypr("Move to Next Desktop", "", 'hl.dsp.window.move({ workspace = "r+1" })'), sep,
      closeWin] })

    m.push({ title: "Help", items: [
      cmd("Keyboard Shortcuts", "⌘K", ["omarchy-menu", "toggle", "learn.keybindings"]),
      cmd("Omarchy Menu", "⌘Space", ["omarchy-menu", "toggle", "root"])] })
    return m
  }

  visible: !vertical && appId !== ""
  implicitWidth: visible ? titles.implicitWidth : 0
  implicitHeight: barSize

  FontMetrics {
    id: titleMetrics
    // Same face the bar draws ("Inter Medium" only resolves through fontconfig).
    font.family: "Inter"
    font.weight: Font.Medium
    font.pixelSize: Style.font.body
  }

  Row {
    id: titles
    anchors.verticalCenter: parent.verticalCenter

    Repeater {
      model: root.menus

      delegate: Item {
        id: titleItem
        required property var modelData
        readonly property bool isOpen: root.openTitle === modelData.title
        // Sized by the title's ink, 9 px each side, so every gap is even
        // whatever the letters' side-bearings ("F" vs "W").
        readonly property rect ink: titleMetrics.tightBoundingRect(modelData.title)
        implicitWidth: Math.ceil(ink.width) + 2 * Style.spaceReal(9)
        implicitHeight: root.barSize

        WidgetButton {
          id: titleButton
          anchors.fill: parent
          fixedWidth: titleItem.width
          bar: root.bar
          text: titleItem.modelData.title
          onPressed: function(mouseButton) {
            if (titleItem.isOpen) root.close()
            else root.openMenu(titleItem.modelData.title, titleItem)
          }
        }

        // Menu scrubbing: once a menu is open, hovering another title opens it.
        HoverHandler {
          onHoveredChanged: if (hovered && root.openTitle !== "" && !titleItem.isOpen) root.openMenu(titleItem.modelData.title, titleItem)
        }
      }
    }
  }

  PopupCard {
    id: popup
    anchorItem: root.openAnchor || root
    bar: root.bar
    owner: root
    open: root.openTitle !== "" && root.openAnchor !== null
    padding: Style.space(5)
    contentWidth: popup.fittedContentWidth(Math.max(Style.space(220), column.implicitWidth))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    Column {
      id: column
      width: parent.width

      Repeater {
        model: root.openItems

        delegate: Item {
          id: row
          required property var modelData
          readonly property bool isSep: modelData.sep === true
          readonly property bool hot: !isSep && rowMouse.containsMouse
          width: column.width
          implicitWidth: label.implicitWidth + shortcut.implicitWidth + Style.space(48)
          implicitHeight: isSep ? Style.space(9) : Style.space(24)

          Rectangle {
            visible: row.isSep
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: Style.space(8)
            anchors.verticalCenter: parent.verticalCenter
            height: 1
            color: Commons.Color.popups.text
            opacity: 0.15
          }

          // Selected row: accent-filled, white text (macOS menu highlight).
          Rectangle {
            visible: row.hot
            anchors.fill: parent
            radius: Style.space(5)
            color: Commons.Color.accent
          }

          Text {
            id: label
            visible: !row.isSep
            textFormat: Text.PlainText
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: Style.space(10)
            text: row.isSep ? "" : row.modelData.label
            color: row.hot ? "#ffffff" : Commons.Color.popups.text
            font.family: root.bar ? root.bar.fontFamily : Style.font.family
            font.pixelSize: Style.font.body
          }

          Text {
            id: shortcut
            visible: !row.isSep
            textFormat: Text.PlainText
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: Style.space(10)
            text: row.isSep ? "" : row.modelData.sc
            color: row.hot ? "#ffffff" : Commons.Color.popups.text
            opacity: row.hot ? 0.9 : 0.5
            font.family: root.bar ? root.bar.fontFamily : Style.font.family
            font.pixelSize: Style.font.body
          }

          MouseArea {
            id: rowMouse
            anchors.fill: parent
            hoverEnabled: true
            enabled: !row.isSep
            onClicked: root.trigger(row.modelData)
          }
        }
      }
    }
  }
}
