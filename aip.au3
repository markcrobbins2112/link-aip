#NoTrayIcon
#include <String.au3>

; Enforce check against $CmdLine array count to exit if zero arguments passed
If $CmdLine == 0 Then Exit

; Capture the raw URI string passed by Windows
Local $sRawUrl = $CmdLineRaw

; Clean up surrounding literal double quotes added by Windows execution handoffs
$sRawUrl = StringRegExpReplace($sRawUrl, '^"+|"+$', '')
$sRawUrl = StringStripWS($sRawUrl, 3) 

; Clean up trailing slashes or backslashes
While StringRight($sRawUrl, 1) = "/" Or StringRight($sRawUrl, 1) = "\"
    $sRawUrl = StringTrimRight($sRawUrl, 1)
WEnd

; --- FIX: STRICT REGEX PARSING ENGINE ---
; Matches "aip://[any characters here][slash or backslash][everything else]"
; [0] = Full string match, [1] = Isolated Verb, [2] = Raw Folder Path Data
Local $aUrlParse = StringRegExp($sRawUrl, "(?i)^aip://([^/\\]+)[/\\]+(.*)$", 3)

Local $sVerb = ""
Local $sData = ""

If Not @error And UBound($aUrlParse) >= 2 Then
    $sVerb = $aUrlParse[0]
    $sData = $aUrlParse[1]
Else
    ; Fallback handling if no path parameters exist (e.g. "aip://cursor")
    $sVerb = StringReplace($sRawUrl, "aip://", "")
    $sVerb = StringRegExpReplace($sVerb, "[/\\]", "")
EndIf

; Enforce strict alphanumeric validation on the script verb filename
$sVerb = StringRegExpReplace($sVerb, "[^a-zA-Z0-9_-]", "")
If $sVerb = "" Then Exit

; Decode URL-encoded data payloads (e.g., translating "%20" into literal spaces)
$sData = _AIP_URLDecode($sData)

; Clean rogue internal quote artifacts twisted inside the data payload
$sData = StringReplace($sData, '"', '')

; Normalize the path string by converting all forward slashes back to Windows backslashes
If StringRegExp($sData, "^[a-zA-Z]:") Then
    $sData = StringReplace($sData, "/", "\")
    ; Flatten any duplicate double backslashes (e.g., C:\\_o to C:\_o)
    $sData = StringRegExpReplace($sData, "\\+", "\\")
EndIf

; Construct the expected path to the standalone target script file
Local $sScriptPath = "C:\_o\__\link-aip\aip-" & $sVerb & ".au3"

; Verify the target script asset exists on disk before dispatching execution
If FileExists($sScriptPath) Then
    ; Default to standard AutoIt installation directory path
    Local $sAutoItExe = RegRead("HKEY_LOCAL_MACHINE\SOFTWARE\AutoItv3\AutoIt", "InstallDir") & "\AutoIt3.exe"
    
    ; Fallback if the registry lookup fails or the path doesn't point to the interpreter
    If Not FileExists($sAutoItExe) Then $sAutoItExe = "C:\Program Files (x86)\AutoIt3\AutoIt3.exe"
    If Not FileExists($sAutoItExe) Then $sAutoItExe = "AutoIt3.exe"
    
    ; Explicitly wrap $sData inside clean quotation blocks so the sub-script reads it as a single string argument
    Run('"' & $sAutoItExe & '" "' & $sScriptPath & '" "' & $sData & '"')
Else
    MsgBox(16, "AIP Error", "The target automation script was not found: " & @CRLF & @CRLF & $sScriptPath)
EndIf

; Helper function to resolve browser percent-encoded string characters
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
