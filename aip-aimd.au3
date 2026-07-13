#NoTrayIcon
#include <String.au3>

; Exit immediately if no URL arguments are passed by Windows
If $CmdLine[0] == 0 Then Exit

; Capture the raw, packed string passed by Windows (e.g., "word C:\path\path")
Local $sRawUrl = $CmdLine[1]

; Basic sanitization to clean trailing slashes or backslashes added by some browsers
If StringRight($sRawUrl, 1) = "/" Or StringRight($sRawUrl, 1) = "\" Then 
    $sRawUrl = StringTrimRight($sRawUrl, 1)
EndIf

; Strip out the optional protocol prefix if invoked via aip://aimd/
Local $sCleanPayload = StringReplace($sRawUrl, "aip://aimd/", "")

; Clean any wrapping quotation marks from the overall string payload
$sCleanPayload = TrimStringElements($sCleanPayload)

; 1. Parse out parameters based strictly on the first space boundary
Local $sParam1 = "_"
Local $sWorkingDir = @WorkingDir

Local $iFirstSpacePos = StringInStr($sCleanPayload, " ")

If $iFirstSpacePos > 0 Then
    ; Extract the template name (everything before the first space)
    $sParam1 = TrimStringElements(StringLeft($sCleanPayload, $iFirstSpacePos - 1))
    
    ; Extract the full directory path (everything after the first space, preserving internal spaces)
    $sWorkingDir = TrimStringElements(StringMid($sCleanPayload, $iFirstSpacePos + 1))
Else
    ; Fallback if no space exists: treat the entire string as the template name targeting @WorkingDir
    If $sCleanPayload <> "" Then $sParam1 = $sCleanPayload
EndIf

Local $sBaseSrcDir = "C:\_o\__\code-markdown-ai\templates\" & $sParam1

; Ensure source template folder structurally exists on disk
If Not FileExists($sBaseSrcDir) Then
    MsgBox(16, "Error", "Source repository template directory does not exist:" & @CRLF & $sBaseSrcDir)
    Exit 2
EndIf

; Ensure working destination folder directory structurally exists on disk
If Not FileExists($sWorkingDir) Then
    MsgBox(16, "Error", "Target working destination directory does not exist:" & @CRLF & $sWorkingDir)
    Exit 4
EndIf

; 2. Define operational arrays for structural loops
Local $aSrcDirs[2] = [$sBaseSrcDir, $sBaseSrcDir & "\AIMD"]
Local $aDstDirs[2] = [$sWorkingDir, $sWorkingDir & "\AIMD"]
Local $sCollisionList = ""

; 3. First Pass: Check all source files for collisions across target folders
For $i = 0 To 1
    Local $sCurrentSrc = $aSrcDirs[$i]
    Local $sCurrentDst = $aDstDirs[$i]
    
    If FileExists($sCurrentSrc) Then
        Local $hSearch = FileFindFirstFile($sCurrentSrc & "\*.*")
        If $hSearch <> -1 Then
            While 1
                Local $sFile = FileFindNextFile($hSearch)
                If @error Then ExitLoop
                
                ; Skip sub-directories, verify files only
                If StringInStr(FileGetAttrib($sCurrentSrc & "\" & $sFile), "D") Then ContinueLoop
                
                ; If file exists at destination, flag as collision mapping
                If FileExists($sCurrentDst & "\" & $sFile) Then
                    $sCollisionList &= $sCurrentDst & "\" & $sFile & @CRLF
                EndIf
            WEnd
            FileClose($hSearch)
        EndIf
    EndIf
Next

; 4. Intercept process loop if collisions are discovered
If $sCollisionList <> "" Then
    ClipPut(StringTrimRight($sCollisionList, 2)) ; Strip trailing CRLF and drop to Clipboard
    MsgBox(48, "Collisions Detected", _
        "Merge stopped! File collisions were detected in the target workspace." & @CRLF & @CRLF & _
        "The list of conflicting files has been copied to your clipboard." & @CRLF & _
        "No files have been modified or overwritten.")
    Exit 3
EndIf

; 5. Second Pass: Perform safe copy operations since no collisions exist
For $i = 0 To 1
    Local $sCurrentSrc = $aSrcDirs[$i]
    Local $sCurrentDst = $aDstDirs[$i]
    
    If FileExists($sCurrentSrc) Then
        ; Ensure target AIMD folder path exists before pushing files into it
        If Not FileExists($sCurrentDst) Then DirCreate($sCurrentDst)
        
        ; Copy command: 8 (FC_NOOVERWRITE) ensures data safety by preventing accidental overwrites
        FileCopy($sCurrentSrc & "\*.*", $sCurrentDst & "\*.*", 8)
    EndIf
Next

Exit 0

; Helper routine strips out outer quotes and extra white space cleanly
Func TrimStringElements($sInput)
    Local $sRes = StringStripWS($sInput, 3)
    ; Strip outer quotes if passed as a single quoted string block
    If StringLeft($sRes, 1) = '"' Then $sRes = StringTrimLeft($sRes, 1)
    If StringRight($sRes, 1) = '"' Then $sRes = StringTrimRight($sRes, 1)
    Return StringStripWS($sRes, 3)
EndFunc
