#Requires AutoHotkey v2.0
#SingleInstance Force
#Warn
#WinActivateForce
#ClipboardTimeout -1
#NoTrayIcon
#Include "..\Sources\Lib.ahk"
SetWorkingDir(A_ScriptDir "\..\Sources")
OnError(HandleError)
OnExit(HandleExit)

class Open_Tests extends Test
{
  Open_Run()
  {
    target := "cmd.exe /D /E:ON /V:OFF /S /C exit >nul"
    config := Path_Combine(A_WorkingDir, "Config.ini")
    saved := IniRead(config, "Run", "Wait", 0)
    try
    {
      IniWrite(0, config, "Run", "Wait")
      pid := Open(target)
      Assert_IsPositive(pid)
      Assert_IsTrue(ProcessExist(pid) > 0)
      ProcessClose(pid)
    }
    finally
      IniWrite(saved, config, "Run", "Wait")
  }
}
Open_Tests()
