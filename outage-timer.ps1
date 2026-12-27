# Asks the website for an answer about every 2 seconds and prints the time and HTTP code.
# 200 = the website works, 000 = no answer. Stop it with Ctrl+C.
# The outage is the time from the first 000 to the next 200.

param([string]$Url = "http://192.168.132.5")

while ($true) {
    $code = curl.exe -s -o NUL -m 2 -w '%{http_code}' $Url
    "$(Get-Date -Format HH:mm:ss)  $code"
    Start-Sleep 2
}
