#NoTrayIcon
#include <String.au3>
;; aip://cursor/C:\_o\__\ce-idx

;ClipPut($CmdLine[0])
; Exit immediately if no URL arguments are passed
If $CmdLine[0] == 0 Then Exit

; Capture the raw URI string passed by Windows (e.g., "aip://verb/data")
Local $sRawUrl = $CmdLine[1]
;MsgBox(16, "AIP", "$sRawUrl " & @CRLF & $sRawUrl)

;ClipPut($sRawUrl)
; Basic sanitization to clean trailing slashes added by some browsers
;If StringRight($sRawUrl, 1) = "/" Then $sRawUrl = StringTrimRight($sRawUrl, 1)

; Strip out the protocol prefix "aip://"
Local $sCleanPayload = $sRawUrl; StringReplace($sRawUrl, "aip://", "")
Local $sData = $sCleanPayload

; Decode URL-encoded data payloads (e.g., translating "%20" into literal spaces)
$sData = _AIP_URLDecode($sData)

; Example usage:
_AIP_OpenAndFocusCursor($sData)

; ==============================================================================
; FUNCTION: _AIP_OpenAndFocusCursor()
; ==============================================================================
Func _AIP_OpenAndFocusCursor($sTargetDirectory)
    ; 1. Clean and normalize input string boundaries
    $sTargetDirectory = StringStripWS($sTargetDirectory, 3)
    If $sTargetDirectory = "" Then Return False
    
    ; Extract just the final folder name (e.g., "ce-idx" from "C:\_o\__\ce-idx")
    Local $sFolderName = $sTargetDirectory
    Local $iLastSlash = StringInStr($sTargetDirectory, "\", 0, -1)
    If $iLastSlash > 0 Then $sFolderName = StringMid($sTargetDirectory, $iLastSlash + 1)
    
    ; 2. Scan open windows to find an exact title match for this workspace directory
    ; Cursor windows use the specific window class: "Chrome_WidgetWin_1"
    Local $aWinList = WinList("[CLASS:Chrome_WidgetWin_1]")
    Local $bFoundAndFocused = False
    
    For $i = 1 To $aWinList
        Local $sTitle = $aWinList[$i]
        Local $hWnd = $aWinList[$i]
        
        ; Match rules: Look for the specific folder name alongside the application tag "Cursor"
        If StringInStr($sTitle, $sFolderName) > 0 And StringInStr($sTitle, "Cursor") > 0 Then
            ; Check if the window is currently minimized, restore it if true
            If BitAND(WinGetState($hWnd), 16) Then WinSetState($hWnd, "", @SW_RESTORE)
            
            ; Force the window directly into foreground system focus
            WinActivate($hWnd)
            $bFoundAndFocused = True
            ExitLoop
        EndIf
    Next
    
    ; 3. Fallback: If no running workspace window matches, launch a completely NEW window
    If Not $bFoundAndFocused Then
        ; Locate local execution paths
        Local $sCursorExePath = @LocalAppDataDir & "\Programs\cursor\Cursor.exe"
        If Not FileExists($sCursorExePath) Then $sCursorExePath = @AppDataDir & "\Local\Programs\cursor\Cursor.exe"
        If Not FileExists($sCursorExePath) Then $sCursorExePath = "C:\Program Files\Cursor\Cursor.exe"
        
        If Not FileExists($sCursorExePath) Then
            MsgBox(16, "AIP Cursor Error", "Cursor editor binary (Cursor.exe) could not be located.")
            Return False
        EndIf
        
        ; FIX: Swapped "-r" with "-n" to explicitly enforce spawning a fresh window context 
        ; instead of overwriting whatever active layout or file you are currently looking at
        Local $sCursorCommand = '"' & $sCursorExePath & '" -n "' & $sTargetDirectory & '"'
        ; ClipPut($sCursorCommand)
        Run($sCursorCommand, "", @SW_HIDE)
    EndIf
    
    Return True
EndFunc

; Helper function to resolve browser-percent encoded string characters
Func _AIP_URLDecode($sInput)
    Local $sOutput = $sInput
    $sOutput = StringReplace($sOutput, "+", " ")
    Local $aMatches = StringRegExp($sOutput, "%[0-9a-fA-F]{2}", 3)
    If Not @error Then
        For $i = 0 To UBound($aMatches) - 1
            Local $sHex = StringRight($aMatches[$i], 2)
            Local $sChar = Chr(Dec($sHex))
            $sOutput = StringReplace($sOutput, $aMatches[$i], $sChar, 1)
        Next
    EndIf
    Return $sOutput
EndFunc
;; aip://cursor/C:\_o\__\link-aip
;; aip://cursor/C:\_o\__\ce-idx