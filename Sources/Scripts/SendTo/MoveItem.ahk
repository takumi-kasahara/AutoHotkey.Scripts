#Requires AutoHotkey v2.0
#SingleInstance Off
#Warn
#WinActivateForce
#ClipboardTimeout -1
#NoTrayIcon
#Include "..\..\Lib.ahk"
SetWorkingDir(A_ScriptDir "\..\..")
OnError(HandleError)

Dialog_MoveItem()

Dialog_MoveItem()
{
  if A_Args.Length == 0
    return
  if A_Args.Length == 1 && !Path_IsDirectory(A_Args[1])
  {
    extension := Path_GetExtensionName(A_Args[1])
    filter := extension ? Path_FriendlyDocName(extension) " (*." extension ")" : unset
    destination := FileSelect("S" 0x10, A_Args[1], "Copy to", filter)
  }
  else
    destination := DirSelect(, , "Copy to")
  if destination == ""
    return
  if A_Args.Length > 1 && !FileExist(destination)
    throw TargetError(Format('"{}" not found.', destination))
  for path In A_Args
    if Path_IsDirectory(path)
      DirMove(path, Path_Combine(destination, Path_GetName(path)))
    else
      FileMove(path, destination, A_Args.Length == 1)
}
