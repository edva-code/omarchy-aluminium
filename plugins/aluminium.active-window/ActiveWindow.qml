import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "aluminium.active-window"


  readonly property var toplevel: ToplevelManager.activeToplevel
  readonly property string title: toplevel ? (toplevel.title || toplevel.appId || "") : ""
  // macOS shows the focused app's name (bold), not the window title; the title stays in the tooltip.
  readonly property var entry: (toplevel && toplevel.appId && DesktopEntries.applications.values.length >= 0) ? DesktopEntries.heuristicLookup(toplevel.appId) : null
  readonly property string appName: entry && entry.name ? entry.name : (toplevel ? (toplevel.appId || toplevel.title || "") : "")
  readonly property int maxLabelWidth: Number(setting("maxWidth", 280))
  readonly property bool tooltipHovered: visible && opacity > 0 && mouseArea.containsMouse

  visible: appName !== "" && !vertical
  // Side padding matched to the menu titles, so the gap to "File" matches the gaps between menus.
  // Same padding as the menu titles, so the name sits one even gap from File.
  readonly property real sidePadding: Style.spaceReal(9)
  implicitWidth: visible ? Math.min(maxLabelWidth, labelText.implicitWidth) + sidePadding * 2 : 0
  implicitHeight: barSize

  Behavior on implicitWidth {
    NumberAnimation { duration: Style.duration(180); easing.type: Easing.OutCubic }
  }

  Item {
    anchors.fill: parent
    anchors.leftMargin: root.sidePadding
    anchors.rightMargin: root.sidePadding
    clip: true

    Text {
      id: labelText
      textFormat: Text.PlainText
      anchors.verticalCenter: parent.verticalCenter
      // Centre the figure height, not the line box (as WidgetButton does), so it lines up with the menus.
      anchors.verticalCenterOffset: (labelMetrics.descent - labelMetrics.ascent + labelMetrics.tightBoundingRect("0").height) / 2
      anchors.left: parent.left
      width: parent.width
      renderType: Text.NativeRendering
      text: root.appName
      color: root.bar ? root.bar.barForeground : Commons.Color.foreground
      font.family: "Inter"  // Bold Inter, a step above the bar's Medium text
      font.pixelSize: Style.font.body
      font.bold: true
      elide: Text.ElideRight
    }

    FontMetrics {
      id: labelMetrics
      font: labelText.font
    }
  }

  MouseArea {
    id: mouseArea
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    cursorShape: Qt.PointingHandCursor

    onClicked: function(mouse) {
      if (!root.toplevel) return
      // Only a middle-click closes: a stray right-click on the app's name
      // (where a Mac user expects a menu) must not lose their work.
      if (mouse.button === Qt.MiddleButton) {
        root.toplevel.close()
      } else {
        root.toplevel.activate()
      }
    }
    onEntered: if (root.bar) root.bar.showTooltip(root, root.title)
    onExited: if (root.bar) root.bar.hideTooltip(root)
  }
}
