#NoTrayIcon
#include <String.au3>
;; aip://cursor/C:\_o\__\ce-idx

; Exit immediately if no URL arguments are passed
If $CmdLine == 0 Then Exit

; Capture the raw URI string passed by Windows (e.g., "aip://verb/data")
Local $sRawUrl = $CmdLine[1]

; Strip out the protocol prefix "aip://" if it's passed down directly
Local $sCleanPayload = StringReplace($sRawUrl, "aip://", "")

; Decode URL-encoded data payloads (e.g., translating "%20" into literal spaces)
Local $sData = _AIP_URLDecode($sCleanPayload)

; Clean up trailing slashes or backslashes added by the browser rendering sandbox
While StringRight($sData, 1) = "/" Or StringRight($sData, 1) = "\"
    $sData = StringTrimRight($sData, 1)
WEnd

; Save the processed string data to the operating system clipboard buffer
ClipPut($sData)

; ==============================================================================
; NOTIFICATION ENGINE: AUDIBLE AND VISUAL
; ==============================================================================
_AIP_TriggerHappyNotification("AIP Data Copied:" & @CRLF & $sData)

; ==============================================================================
; FUNCTION: _AIP_TriggerHappyNotification()
; ==============================================================================
Func _AIP_TriggerHappyNotification($sText)
    ; Trim down overly long data strings so the tooltip card remains compact
    If StringLen($sText) > 100 Then $sText = StringLeft($sText, 97) & "..."
    
    ; 1. Query your system display architecture for total active desktop area pixels
    Local $iXPos = @DesktopWidth - 280  ; Backs up 280 pixels from the right monitor edge
    Local $iYPos = @DesktopHeight - 80  ; Backs up 80 pixels from the bottom taskbar edge
    
    ; 2. Paint the floating tooltip card at the exact target coordinates
    ToolTip($sText, $iXPos, $iYPos)
    
    ; 3. Play a cheerful, ascending chiptune sequence (Frequency in Hz, Duration in ms)
    Beep(587, 80)   ; Note D5 (Short, bright setup tone)
    Sleep(30)       ; Tiny gap for punchy separation
    Beep(880, 150)  ; Note A5 (Higher, sustaining happy resolution tone)
    
    ; 4. Hold the tooltip on screen for the rest of the 2-second notification window
    Sleep(1740)     ; 2000ms total minus beep durations
    
    ; 5. Clear the tooltip away from screen memory before exiting the program thread
    ToolTip("")
EndFunc

; ==============================================================================
; FUNCTION: _AIP_URLDecode()
; ==============================================================================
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

;aip://copy/abcd