#Requires AutoHotkey v2.0
#SingleInstance Force

; Require administrative privileges to ensure that keystrokes work in Diablo IV.
if(!A_IsAdmin) {
 try Run('*RunAs "' A_ScriptFullPath '"')
 ExitApp
}

/** The selection string used to target Diablo IV.
 * @type {String} */
global diablo := "ahk_exe Diablo IV.exe"


/** Toggles the primary looping timer.
 * @param {Boolean} [force] - Forces the timer state to be a certain boolean value if included. Toggles it if not included.
 * @param {Number} [delay=50] - The delay to use between each execution of the act() timer loop.
 * @example repeatAbilities() */
repeatAbilities(force?, delay:=50) {
 /** A list of strings to cycle through using {@link Send}.
  * @type {Array} */
 static actions := ["4", "3", "1", "2"]
 /** An additional string to append to each action in {@link repeatAbilities~actions}
  * @type {String} */
 static follow_up := "{RButton}"

 static active := false
 static state := false
 static index := 1

 /** A timer loop which sends each action in {@link repeatAbilities~actions} in turn, all with {@link repeatAbilities~follow_up}.
  * The loop will exit if {@link repeatAbilities~state} becomes false.
  * @example SetTimer(timer, delay) */
 static timer() {
  ; If the timer should be active and Diablo IV exists,
  if(state && WinExist(diablo)) {
   ; If Diablo IV is active,
   if(WinActive(diablo)) {
    ; Send the current action.
    Send(actions[index] follow_up)
    index := index >= actions.Length ? 1 : index + 1
   }
  } else {
   ; Disable the timer.
   active := false
   index := 1
   SetTimer(, 0)
  }
 }

 ; Set `state` to the Boolean coersion of 'force' if it exists. Otherwise, invert `state`.
 state := IsSet(force) ? force ? true : false : !state
 ; If the timer isn't active but should be, activate it.
 if(state && !active) {
  active := true
  SetTimer(timer, delay)
 }
}

#HotIf WinActive(diablo)
 ; Tilde - Toggle a loop which casts all abilities.
 `::repeatAbilities()

 ; Disable the loop which casts all abilities if any of the following keys are pressed:
 ; a, c, d, n, o, p, r, s, u, y, Tab, LWin, RWin, Escape
 ; Add more using ~*Key:: as desired, replacing "Key" with your desired key or key name.
 ~*a::
 ~*c::
 ~*d::
 ~*n::
 ~*o::
 ~*p::
 ~*r::
 ~*s::
 ~*u::
 ~*y::
 ~*Tab::
 ~*LWin::
 ~*RWin::
 ~*Escape::repeatAbilities(false)
#HotIf