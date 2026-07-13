#NoTrayIcon
#include <String.au3>
#include <File.au3>

; 1. Grab incoming protocol string from raw command line inputs
Local $sReceivedData = ""

; Check raw command line string first (required for Windows Protocol handlers)
If $CmdLineRaw <> "" Then
    $sReceivedData = $CmdLineRaw
ElseIf $CmdLine[0] > 0 Then
    $sReceivedData = $CmdLine[1]
Else
    MsgBox(16, "Zdotter Router Error", _
        "No protocol argument payload was provided to the router script." & @CRLF & @CRLF & _
        "If you ran this manually, pass the link as a parameter. Example:" & @CRLF & _
        'aip-z.exe "aip://z/202607010840000001"')
    Exit 1
EndIf

; Parse out just the clean 18-digit number string from any format variants
Local $aSuffixMatch = StringRegExp($sReceivedData, "([0-9]{18})", 3)
If @error Or UBound($aSuffixMatch) = 0 Then
    MsgBox(16, "Zdotter Router Error", "Could not find a valid 18-digit Zdot ID inside the input string:" & @CRLF & $sReceivedData)
    Exit 1
EndIf

Local $sZdotID = $aSuffixMatch[0]

; Break down the 18-digit ID into chronological shard components
Local $sYear   = StringMid($sZdotID, 1, 4)
Local $sMonth  = StringMid($sZdotID, 5, 2)
Local $sDay    = StringMid($sZdotID, 7, 2)
Local $sRest   = StringMid($sZdotID, 9, 10)

; 2. Point directly to the hardcoded Index Directory
Local $sZdotDir = "C:\$data\zdoti"
Local $sZdotiFile = $sZdotDir & "\" & $sYear & "\" & $sMonth & "\" & $sDay & "\" & $sRest & ".zdoti"

If Not FileExists($sZdotiFile) Then
    MsgBox(16, "Zdotter Router Error", "The registry trace index file does not exist:" & @CRLF & $sZdotiFile)
    Exit 1
EndIf

; 3. Read the target absolute path from the first line of the .zdoti file
Local $hFile = FileOpen($sZdotiFile, 0)
If $hFile = -1 Then
    MsgBox(16, "Zdotter Router Error", "Failed to open index pointer archive line.")
    Exit 1
EndIf

Local $sTargetFilePath = FileReadLine($hFile, 1)
FileClose($hFile)

$sTargetFilePath = StringStripWS($sTargetFilePath, 3)

If Not FileExists($sTargetFilePath) Then
    MsgBox(16, "Zdotter Router Error", "The file pointed to by this anchor link does not exist on your computer:" & @CRLF & $sTargetFilePath)
    Exit 1
EndIf

; 4. SCAN THE TARGET FILE FOR THE ANCHOR LINE (Operational Behavior Section 4.3)
Local $iTargetLine = 1
Local $iTargetCol = 1
Local $sSearchAnchor = "z." & $sZdotID

Local $hTargetFile = FileOpen($sTargetFilePath, 0) ; Open target in read mode
If $hTargetFile <> -1 Then
    Local $iCurrentLine = 0
    While 1
        $iCurrentLine += 1
        Local $sLineText = FileReadLine($hTargetFile)
        If @error = -1 Then ExitLoop ; End of file reached
        
        ; Find position of 'z.2026...' within this text string
        Local $iPos = StringInStr($sLineText, $sSearchAnchor)
        If $iPos > 0 Then
            $iTargetLine = $iCurrentLine
            $iTargetCol = $iPos
            ExitLoop ; Anchor found, stop scanning lines!
        EndIf
    WEnd
    FileClose($hTargetFile)
EndIf

; 5. Navigation: Fire open the file inside Cursor snapped to line numbers
Local $sEditorCmd = "cursor.cmd"
If EnvGet("LOCALAPPDATA") <> "" And FileExists(EnvGet("LOCALAPPDATA") & "\Programs\cursor\Cursor.exe") Then
    $sEditorCmd = '"' & EnvGet("LOCALAPPDATA") & '\Programs\cursor\Cursor.exe"'
EndIf

; Execute with the --goto flag using syntax -> file:line:column
Local $sExecArgs = ' --goto "' & $sTargetFilePath & ':' & $iTargetLine & ':' & $iTargetCol & '"'
Run($sEditorCmd & $sExecArgs, "", @SW_HIDE)

Exit 0
