#Requires AutoHotkey v2.0
#SingleInstance Off
#Warn
#WinActivateForce
#ClipboardTimeout -1
#NoTrayIcon
#Include "..\..\Lib.ahk"
SetWorkingDir(A_ScriptDir "\..\..")
OnError(HandleError)

Dialog_NewShortcut()

Dialog_NewShortcut()
{
  if A_Args.Length == 0
    return
  destination := A_Args.Length == 1
    ? FileSelect("S" (0x10 ^ 0x20), A_Args[1] ".lnk", "Create Shortcut", "Shortcut (*.lnk)")
      : DirSelect(, , "Create Shortcut")
  if destination == ""
    return
  for path In A_Args
  {
    if !FileExist(path)
      continue
    if A_Args.Length > 1 && !FileExist(destination)
      throw TargetError(Format('"{}" not found.', destination))
    lnk := A_Args.Length == 1 ? destination : Path_Combine(destination, Path_GetName(path) ".lnk")
    if !(Path_GetExtensionName(lnk) ~= "^(?i:lnk)$")
      lnk .= ".lnk"
    FileCreateShortcut(path, lnk)
  }
}
