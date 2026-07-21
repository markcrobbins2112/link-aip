; file: C:\_o\__\link-aip\aip-hi.au3
#NoTrayIcon

Local $sReceivedData = ""
If $CmdLine[0] > 0 Then
    $sReceivedData = $CmdLine[1]
Else
    $sReceivedData = "[No data received]"
EndIf

MsgBox(64, "AIP Action: Hi", "Hello! The protocol transmitted this data package:" & @CRLF & @CRLF & $sReceivedData)
; aip://hi/there
; file: C:\_o\__\link-aip\aip-hi.au3
