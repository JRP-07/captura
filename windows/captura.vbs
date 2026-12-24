Set shell = CreateObject("WScript.Shell")
script = Replace(WScript.ScriptFullName, ".vbs", "-api.ps1")
shell.Run "powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & script & """", 0, False
