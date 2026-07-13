#NoTrayIcon

; 1. Verify that a folder path parameter was passed
Local $sTargetDirectory = ""
If $CmdLine[0] > 0 Then
    $sTargetDirectory = $CmdLine[1]
Else
    MsgBox(16, "AIP Dopus Error", "No directory path was provided in the data payload.")
    Exit
EndIf

; 2. Define the local program binary paths for Directory Opus
Local $sDopusrtPath = "C:\\Program Files\\GPSoftware\\Directory Opus\\dopusrt.exe"

If Not FileExists($sDopusrtPath) Then
    Local $sRegPath = RegRead("HKEY_LOCAL_MACHINE\\SOFTWARE\\GPSoftware\\Directory Opus", "InstallDir")
    If $sRegPath <> "" Then $sDopusrtPath = StringRegExpReplace($sRegPath, "\\\\+$", "") & "\\dopusrt.exe"
EndIf

If Not FileExists($sDopusrtPath) Then
    MsgBox(16, "AIP Dopus Error", "Directory Opus helper binary (dopusrt.exe) could not be found.")
    Exit
EndIf

; 3. Execute the internal Dopus command wrapper with native CLI parameters
; /acmd               -> Target the last active lister window context
; NEWTAB=findexisting -> Switch to the tab if the folder path is already open
; tofront             -> Pull the lister window into foreground focus
Local $sDopusCommand = '"' & $sDopusrtPath & '" /acmd Go "' & $sTargetDirectory & '" NEWTAB=findexisting,tofront'

; Optional: Store the exact string in clipboard to verify formatting if debugging
;ClipPut($sDopusCommand)

; Run the target process hidden
Run($sDopusCommand, "", @SW_HIDE)

; aip://dopus/C:\_o\__\link-aip