#NoTrayIcon

#include <MsgBoxConstants.au3>
; aip://obsidian/C:\_o\__\link-aip
; aip://obsidian/C:\_o\__\code-markdown-ai
; aip://obsidian/C:\_o\__\app-strokesplus


; 1. Verify that a folder path parameter was passed from the aip.exe router
If $CmdLine[0] < 1 Then
    MsgBox(16, "AIP Obsidian Error", "No target folder parameter was provided.")
    Exit 1
EndIf

Local $sTargetDirectory = $CmdLine[1]
Local $sTd = $CmdLine[1]
;MsgBox(16, "AIP $sTargetDirectory", $sTargetDirectory)


; Normalize trailing backslashes out of the input parameter
If StringRight($sTargetDirectory, 1) = "\" Then $sTargetDirectory = StringTrimRight($sTargetDirectory, 1)
;MsgBox(16, "AIP $sTargetDirectory", $sTargetDirectory)

; Extract the clean Basename of the folder (e.g., "link-aip" from "C:\_o\__\link-aip")
Local $sBaseName = ""
Local $iLastSlash = StringInStr($sTargetDirectory, "\", 0, -1)
If $iLastSlash > 0 Then
    $sBaseName = StringMid($sTargetDirectory, $iLastSlash + 1)
Else
    $sBaseName = $sTargetDirectory
EndIf

Local $sNewJunctionLink = $sTargetDirectory & "\.obsidian"

; 2. Check if TARGETDIR has .obsidian
If Not FileExists($sNewJunctionLink) Then
    ; False - then ask to make junction and icon
    Local $iChoice = MsgBox(($MB_YESNO + $MB_ICONQUESTION), "AIP Obsidian - Vault Setup", _
        "This directory is not an Obsidian vault. No '.obsidian' configuration folder was found." & @CRLF & @CRLF & _
        "Would you like to create a directory junction pointing to 'C:\_o\.obsidian' and apply the vault icon?")
        
    If $iChoice == $IDYES Then
        Local $sJunctionScript = "C:\_o\__\app-obsidian\junction-to-obsidian-quiet.au3"
        
        If Not FileExists($sJunctionScript) Then
            MsgBox(16, "AIP Obsidian Error", "Could not locate your core junction script at:" & @CRLF & $sJunctionScript)
            Exit 2
        EndIf
        
        Local $sAutoItExe = RegRead("HKEY_LOCAL_MACHINE\SOFTWARE\AutoItv3\AutoIt", "InstallDir") & "\AutoIt3.exe"
        If Not FileExists($sAutoItExe) Then $sAutoItExe = "C:\Program Files (x86)\AutoIt3\AutoIt3.exe"
        If Not FileExists($sAutoItExe) Then $sAutoItExe = "AutoIt3.exe"
        
        ShellExecuteWait($sAutoItExe, '"' & $sJunctionScript & '" "' & $sTargetDirectory & '"', "", "", @SW_HIDE)
        
        Sleep(500)
        
        If Not FileExists($sNewJunctionLink) Then Exit 3
    Else
        Exit 0
    EndIf
EndIf

; 3. FIX: NATIVELY EVALUATE JSON OBJECT REGISTRY
Local $sJsonPath = "C:\Users\Mark Robbins\AppData\Roaming\obsidian\obsidian.json"
Local $bVaultExistsInJson = False

If FileExists($sJsonPath) Then
    Local $sJsonContent = FileRead($sJsonPath)
    
    ; Initialize the background scripting context engine
    Local $oScript = ObjCreate("ScriptControl")
    If IsObj($oScript) Then
        $oScript.Language = "JScript"
        
        ; Inject a JS function that evaluates the text block safely as an active dictionary object
        Local $sJScriptCode = _
            "function checkVaultPath(jsonStr, targetPath) {" & _
            "    try {" & _
            "        var data = eval('(' + jsonStr + ')');" & _
            "        if (!data || !data.vaults) return false;" & _
            "        for (var id in data.vaults) {" & _
            "            if (data.vaults[id].path && data.vaults[id].path.toLowerCase() === targetPath.toLowerCase()) {" & _
            "                return true;" & _
            "            }" & _
            "        }" & _
            "    } catch(e) {}" & _
            "    return false;" & _
            "}"
            
        $oScript.AddCode($sJScriptCode)
        
        ; Natively read whether the target string path object exists inside the database map
        $bVaultExistsInJson = $oScript.Run("checkVaultPath", $sJsonContent, $sTargetDirectory)
    EndIf
EndIf

; Look up executable locations
Local $sObsidianExePath = @LocalAppDataDir & "\Programs\obsidian\Obsidian.exe"
If Not FileExists($sObsidianExePath) Then $sObsidianExePath = @AppDataDir & "\Local\Programs\obsidian\Obsidian.exe"
If Not FileExists($sObsidianExePath) Then $sObsidianExePath = "C:\Program Files\Obsidian\Obsidian.exe"

If Not FileExists($sObsidianExePath) Then
    MsgBox(16, "AIP Obsidian Error", "Obsidian binary (Obsidian.exe) could not be located.")
    Exit 4
EndIf

; 4. Branch based on object verification properties
If $bVaultExistsInJson Then
    ; Open vault via protocol link if the path object was fully verified
    Local $sObsidianCommand = '"' & $sObsidianExePath & '" "obsidian://open?vault=' & _AIP_SimpleURLEncode($sBaseName) & '"'
    Run($sObsidianCommand, "", @SW_HIDE)
Else
    ; Otherwise trigger the choose vault macro sequence
    Local $sObsidianCommand = '"' & $sObsidianExePath & '" "obsidian://choose-vault"'
    ;Local $sObsidianCommand = "obsidian://choose-vault"
    Run($sObsidianCommand, "", @SW_HIDE)
    
    WinWait("Obsidian", "", 10)
    Local $hWnd = WinGetHandle("Obsidian")
    
    If $hWnd <> 0 Then
        WinActivate($hWnd)
        WinWaitActive($hWnd, "", 5)
        
        ControlSend($hWnd, "", "", "{TAB}")
        Sleep(150)
        ControlSend($hWnd, "", "", "{TAB}")
        Sleep(150)
        ControlSend($hWnd, "", "", "{ENTER}")
        ;exit
        
        WinWait("Open folder as vault", "", 5)
        Local $hDialogWnd = WinGetHandle("Open folder as vault")
        If $hDialogWnd == 0 Then $hDialogWnd = WinGetHandle("Select Folder")
        
        If $hDialogWnd <> 0 Then
            WinActivate($hDialogWnd)
            WinWaitActive($hDialogWnd, "", 3)
            ;MsgBox(16, "AIP $sTargetDirectory", $sTd)
            ClipPut($sTd)

            
            ControlSend($hDialogWnd, "", "", "^v")
            Sleep(250)
            ControlSend($hDialogWnd, "", "", "{ENTER}")
            Sleep(250)
            ControlSend($hDialogWnd, "", "", "{ENTER}")
            Sleep(1250)
            Send("{ENTER}")
            Sleep(1250)
            Send("{ESC}")
        EndIf
    EndIf
EndIf

; ==============================================================================
; HELPER FUNCTION: _AIP_SimpleURLEncode()
; ==============================================================================
Func _AIP_SimpleURLEncode($sInput)
    Local $sOutput = ""
    Local $aChars = StringSplit($sInput, "")
    For $i = 1 To $aChars[0]
        Local $sChar = $aChars[$i]
        If StringRegExp($sChar, "[A-Za-z0-9\-_.~]") Then
            $sOutput &= $sChar
        ElseIf $sChar = " " Then
            $sOutput &= "%20"
        Else
            $sOutput &= "%" & Hex(Asc($sChar), 2)
        EndIf
    Next
    Return $sOutput
EndFunc

; aip://obsidian/C:\_o\__\link-aip