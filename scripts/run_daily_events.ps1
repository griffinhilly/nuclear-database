# Daily events run (Windows Task Scheduler "NuclearDB Daily Events").
# Purpose: list reactor events reported elsewhere that this site does not show yet. Read-only: never changes the database.
# Outputs: audit/freshness/daily/<yyyy-MM-dd>.txt (report, written by the script) and .log (this run). ATTENTION.txt exists only while there is something nobody has read:
# delete it after reading. Exit code: 0 nothing new, 1 new items, 2 a source could not be read.
# -Notify <script>: optional Python script that sends the text on its stdin as a message. Called only when the exit code is not 0.
param([string]$Notify = '')
$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
$dir = Join-Path $root 'audit\freshness\daily'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$out = Join-Path $dir "$(Get-Date -Format 'yyyy-MM-dd').log"
& 'C:\Python314\python.exe' -X utf8 scripts\daily_events.py 2>&1 | Out-File -FilePath $out -Encoding utf8
$code = $LASTEXITCODE
"exit code $code" | Out-File -FilePath $out -Append -Encoding utf8
if ($code -ne 0) { "$out (exit $code)" | Out-File -FilePath (Join-Path $dir 'ATTENTION.txt') -Append -Encoding utf8 }
if ($code -ne 0 -and $Notify) {
    $items = @(Get-Content $out -Encoding utf8 | Where-Object { $_ -match '^\s+- |^FAILED|Error' })
    $head = if ($code -eq 1) { "Nuclear database daily check: $($items.Count) new item(s)" } else { 'Nuclear database daily check: a source could not be read' }
    $OutputEncoding = New-Object System.Text.UTF8Encoding $false
    $sent = (@($head) + $items + "Full report: $out") -join "`n" | & 'C:\Python314\python.exe' -X utf8 $Notify
    "notify: $sent" | Out-File -FilePath $out -Append -Encoding utf8
}
exit $code
