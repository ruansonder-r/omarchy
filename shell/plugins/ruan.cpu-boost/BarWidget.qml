import QtQuick
import Quickshell.Io
import qs.Ui

BarWidget {
  id: root
  moduleName: "ruan.cpu-boost"

  readonly property string boostPath: "/sys/devices/system/cpu/cpufreq/boost"

  readonly property string helper: {
    var dir = String(Qt.resolvedUrl("."))
    if (dir.indexOf("file://") === 0) dir = dir.substring(7)
    return dir.replace(/\/$/, "") + "/cpu-boost"
  }

  readonly property int pollSeconds: Math.max(1, Math.min(3600, parseInt(setting("pollSeconds", 5), 10) || 5))

  property bool boostOn: false
  property bool supported: true
  property int baseMhz: 0
  property int boostMhz: 0

  readonly property int currentMhz: boostOn ? boostMhz : baseMhz
  readonly property string clockText: currentMhz > 0 ? (currentMhz / 1000).toFixed(2) + " GHz" : ""

  visible: supported
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Component.onCompleted: {
    refresh()
    statusProcess.running = true
  }

  function refresh() {
    boostFile.reload()
    var raw = String(boostFile.text()).trim()
    supported = raw !== ""
    boostOn = raw === "1"
  }

  function toggleBoost() {
    if (toggleProcess.running) return
    toggleProcess.running = true
  }

  function applyStatus(raw) {
    var data
    try {
      data = JSON.parse(String(raw))
    } catch (e) {
      return
    }
    if (!data || typeof data !== "object") return
    baseMhz = Number(data.baseMhz) || 0
    boostMhz = Number(data.boostMhz) || 0
  }

  Timer {
    interval: root.pollSeconds * 1000
    running: true
    repeat: true
    onTriggered: root.refresh()
  }

  // blockAllReads makes reload() synchronous, so text() returns the contents read on this tick.
  FileView {
    id: boostFile
    path: root.boostPath
    blockAllReads: true
    printErrors: false
  }

  Process {
    id: statusProcess
    command: [root.helper, "status"]
    stdout: StdioCollector { waitForEnd: true; onStreamFinished: root.applyStatus(text) }
    stderr: StdioCollector { waitForEnd: true }
  }

  Process {
    id: toggleProcess
    command: [root.helper, "toggle"]
    stdout: StdioCollector { waitForEnd: true }
    stderr: StdioCollector { waitForEnd: true }
    onExited: root.refresh()
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.boostOn ? "󰓅" : "󰾆"
    active: root.boostOn
    tooltipText: (root.boostOn ? "CPU boost on" : "CPU boost off")
      + (root.clockText !== "" ? " · P-cores " + root.clockText : "")
    onPressed: function () { root.toggleBoost() }
  }
}
