import QtQuick
import ".."

BatteryWidget {
  device: "keyboard"
  icon: "󰌌"
  reading: Services.keyboardBattery
}
