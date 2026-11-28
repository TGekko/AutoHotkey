#SingleInstance Force
#NoTrayIcon
DetectHiddenWindows true

; Wait for Voicemeeter.
WinWait "ahk_exe voicemeeter8.exe"

; Load the Voicemeeter Remote DLL, Login, and Logout OnExit.
DllCall("LoadLibrary", "Str", "C:\Program Files (x86)\VB\Voicemeeter\VoicemeeterRemote64.dll")
OnExit((*) => DllCall("VoicemeeterRemote64\VBVMR_Logout"))

; An airlock for checking that you're logged in. See EnsureLogin().
global loggedin := [false, false]
; Storage for parameters to lower the need to read parameters consecutively.
global storage := Map()

/** Ensures a consistent connection to the Voicemeeter Remote API.
 * @example SetTimer(EnsureLogin, 2000)
 */
EnsureLogin() {
 global loggedin
 if(DllCall("VoicemeeterRemote64\VBVMR_GetVoicemeeterType", "Int*", &temp:=0, "Int") = 0) {
  loggedin[1] := true
  loggedin[2] := true
 } else {
  if(loggedin[2]) {
   DllCall("VoicemeeterRemote64\VBVMR_Logout")
   loggedin[1] := false
   loggedin[2] := false
  }
  if(!loggedin[1]) {
   if(DLLCall("VoicemeeterRemote64\VBVMR_Login", "Int") >= 0) {
    loggedin[1] := true
   }
  }
 }
}
SetTimer(EnsureLogin, 2000)

/** Gets a value from Voicemeeter.
 * @param {string} request - The parameter name.
 * @returns {number} The retrieved value.
 * @example VMGet("Bus[1].mode.normal")
 */
VMGet(request) {
 if(DllCall("VoicemeeterRemote64\VBVMR_IsParametersDirty", "Int"))
  storage.clear()
 if(storage.has(request))
  return storage.get(request)
 DllCall("VoicemeeterRemote64\VBVMR_GetParameterFloat", "AStr", request, "Float*", &get:=0, "Int")
 storage.set(request, get)
 return get
}

/** Sets a value in Voicemeeter.
 * @param {string} request - The parameter name.
 * @param {number} value - The value to apply.
 * @example VMSet("Bus[1].mode.nomral", 1)
 */
VMSet(request, value) {
 Loop {
  if(DllCall("VoicemeeterRemote64\VBVMR_SetParameterFloat", "AStr", request, "Float", value, "Int") == 0)
   break
  Sleep(5)
 } Until(A_Index = 10)
 storage.set(request, value)
}

/** Keeps a number within a specified range.
 * @param {number} min - The minimum allowed value.
 * @param {number} value - The number to clamp.
 * @param {number} max - The maximum allowed value.
 * @returns {number} The clamped value.
 * @example clamp(0, my_value, 100)
 */
clamp(min, value, max) => min > value ? min : max < value ? max : value

/** Sets the volume.
 * @param {number} volume - The volume value or adjustment amount.
 * @param {number} [mod=0] - The modification mode:
 * @example
 *  0 ; Directly sets the Bus volume to `volume` and resets the Primary Input volume.
 *  1 ; Modifies the Bus volume by `volume`.
 *  2 ; Modifies the Primary Input volume by `volume`.
 */
volume(volume, mod:=0) {
 if(mod = 2)
  VMSet("Strip[5].Gain", clamp(-60, VMGet("Strip[5].Gain")+volume, 12))
 else {
  if(mod = 0)
   VMSet("Strip[5].Gain", 0)
  Loop {
   request := "Bus[" (A_Index-1) "].Gain"
   VMSet(request, mod = 0 ? volume : clamp(-60, VMGet(request)+volume, 12))
  } Until(A_Index = 5)
 }
}

#HotIf WinExist("ahk_exe voicemeeter8.exe")
 ^Backspace::
 ^NumpadDot::VMSet("Command.Restart", 1)
 ^NumpadDiv::VMSet("Bus[1].Mute", VMGet("Bus[1].Mute") ? 0 : 1)
 ^NumpadAdd::
 ^=::volume(1.2, 1)
 ^NumpadSub::
 ^-::volume(-1.2, 1)
 ^+NumpadAdd::
 ^+=::volume(1.2, 2)
 ^+NumpadSub::
 ^+-::volume(-1.2, 2)
 ^Numpad0::
 ^`::volume(-60)
 ^Numpad1::
 ^1::volume(-54)
 ^Numpad2::
 ^2::volume(-48)
 ^Numpad3::
 ^3::volume(-42)
 ^Numpad4::
 ^4::volume(-36)
 ^Numpad5::
 ^5::volume(-30)
 ^Numpad6::
 ^6::volume(-24)
 ^Numpad7::
 ^7::volume(-18)
 ^Numpad8::
 ^8::volume(-12)
 ^Numpad9::
 ^9::volume(-6)
 ^NumpadMult::
 ^0::volume(0)
#HotIf