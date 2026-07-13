#NoTrayIcon

; Verify that the main router successfully passed the data payload argument
If $CmdLine[0] == 0 Then Exit

; Capture the data payload sent from the router script
Local $sDataPayload = $CmdLine[1]

; MsgBox(64, "AIP Action: Brain", "Hello! The protocol transmitted this data package:" & @CRLF & @CRLF & $sDataPayload)
; aip://brain/e6_stYxkVkqlBSoNuAu5IA/XoqZn-sse06cIJuOhV6maQ/C
; http://aip/brain/e6_stYxkVkqlBSoNuAu5IA/XoqZn-sse06cIJuOhV6maQ/C
; 
; brain://api.thebrain.com/e6_stYxkVkqlBSoNuAu5IA/XoqZn-sse06cIJuOhV6maQ/C
; --- RECONSTRUCTION ENGINE ---
; Because the main script flattens path schemes for files, we need to convert
; backslashes back into forward slashes and prepend the target protocol.
Local $sBrainUrl = StringReplace($sDataPayload, "\", "/")
$sBrainUrl = "brain://api.thebrain.com/" & $sBrainUrl

; Send the clean reconstructed deep-link to Windows to open natively in TheBrain 14
ShellExecute($sBrainUrl)
