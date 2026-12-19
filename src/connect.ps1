# One-time: save credential encrypted with DPAPI (only this user on this PC can decrypt).
param([string]$Server, [string]$Store = "$HOME\.winrm")
New-Item -ItemType Directory -Force $Store | Out-Null
Get-Credential | Export-Clixml "$Store\$Server.cred"

# Every run: invoke the health script over WinRM HTTPS (5986).
function Invoke-Health($Server, $Store = "$HOME\.winrm") {
  $cred = Import-Clixml "$Store\$Server.cred"
  $opt  = New-PSSessionOption -SkipCACheck -SkipCNCheck   # lab certs; use a real CA in prod
  Invoke-Command -ComputerName $Server -Port 5986 -UseSSL -Credential $cred -SessionOption $opt `
    -FilePath "$PSScriptRoot\health.ps1"
}
