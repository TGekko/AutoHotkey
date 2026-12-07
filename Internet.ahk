#SingleInstance Force
#NoTrayIcon
#Include "Common.ahk"
for(name in GetSetting('Internet Executables', true))
 GroupAdd("browsers", "ahk_exe " name)
dark := { Hwnd: 0 }
light := false
theatrefocus := 0


#HotIf WinActive("ahk_group browsers")
 !+Left::Send("!{Left}")
 !+Right::Send("!{Right}")
 ^+#/:: {
  global dark
  global theatrefocus
  if(!hide(dark)) {
   dark := Gui("+AlwaysOnTop +ToolWindow -Caption +LastFound", "AutoHotkey :: Internet.ahk > GUI")
   dark.BackColor := "000000"
   WinSetTransColor("100100", dark.Hwnd)
   theatrefocus := WinGetID("A")
   WinGetPos(&x, &y, &w, &h, theatrefocus)
   WinMove(x, y-61,,, theatrefocus)
   x += 14
   y += 61 ; Change this number above and in hide()
   w -= 24
   h -= 132
   dark.Add("Progress", "x" x " y" y " w" w " h" h " c100100 background100100 vwindow", 100)
   dark.Show("x0 y0 w" A_ScreenWidth " h" A_ScreenHeight " NoActivate")
  }
 }
 F7:: {
  win := WinGetID('A')
  WinActivate('ahk_class Shell_TrayWnd ahk_exe explorer.exe')
  Send('{F7}')
  WinActivate(win)
 }
#HotIf WinActive("AutoHotkey :: Internet.ahk > GUI")
 LButton up::hide(dark)
#HotIf WinExist("AutoHotkey :: Internet.ahk > GUI")
 ~Delete::hide(dark)
 ~Pause::dark["window"].Visible := !dark["window"].Visible
 ~`:: {
  global light
  if(light) {
   dark.BackColor := "000000"
   light := false
  } else {
   dark.BackColor := "FFFFFF"
   light := true
  }
 }
#HotIf



hide(ui) {
 global theatrefocus
 try {
  WinExist(ui.Hwnd)
  ui.Destroy()
  try {
   WinGetPos(&x, &y, &w, &h, theatrefocus)
   WinMove(x, y+61,,, theatrefocus)
  }
  return true
 }
 return false
}