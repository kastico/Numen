.pragma library

function titleFor(id, fallback) {
  var s = String(id || "")
  switch (s) {
  case "AiUsage": return "AI usage"
  case "System": return "System"
  case "Display": return "Display"
  case "Bluetooth": return "Bluetooth"
  case "Audio": return "Sound"
  case "Network": return "Network"
  case "Battery": return "Battery"
  case "Updates": return "Updates"
  case "Notifications": return "Notifications"
  case "Clock": return "Clock"
  case "Workspaces": return "Workspaces"
  case "Menu": return "Menu"
  }
  return fallback || s.split("/").pop().replace(/\.qml$/i, "")
}

function glyphFor(id) {
  var s = String(id || "")
  switch (s) {
  case "AiUsage": return "󰚩"
  case "System": return "󰍛"
  case "Display": return "󰍹"
  case "Bluetooth": return "󰂯"
  case "Audio": return "󰕾"
  case "Network": return "󰖟"
  case "Battery": return "󰁹"
  case "Updates": return "󰇚"
  case "Notifications": return "󰂚"
  case "Clock": return "󰥔"
  case "Workspaces": return "▦"
  case "Menu": return "✦"
  }
  return "◆"
}
