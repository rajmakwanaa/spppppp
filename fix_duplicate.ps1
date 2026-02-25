$file = "lib/features/stats/ui/stats_tab_redesigned.dart"
$lines = Get-Content $file
$newLines = @()
for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($i -ne 22) {
        $newLines += $lines[$i]
    }
}
$newLines | Set-Content $file
Write-Host "Fixed! Duplicate line removed."
