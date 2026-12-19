import ".."

BarButton {
  glyph: "\uf0c9"
  onClicked: Config.ipc("menu", "toggle")
}
