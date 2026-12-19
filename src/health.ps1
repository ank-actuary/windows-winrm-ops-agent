# Runs on the remote Windows server via WinRM; emits one JSON document.
$os = Get-CimInstance Win32_OperatingSystem
$disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
  [pscustomobject]@{ drive=$_.DeviceID; size_gb=[math]::Round($_.Size/1GB,1); free_pct=[math]::Round(100*$_.FreeSpace/$_.Size,1) } }
$pending = (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired') -or
           (Test-Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\PendingFileRenameOperations')
$svc = Get-Service | Where-Object { $_.StartType -eq 'Automatic' -and $_.Status -ne 'Running' } | Select-Object -ExpandProperty Name
[pscustomobject]@{
  host=$env:COMPUTERNAME; uptime_days=[math]::Round(((Get-Date)-$os.LastBootUpTime).TotalDays,1)
  mem_used_pct=[math]::Round(100*(1-$os.FreePhysicalMemory/$os.TotalVisibleMemorySize),1)
  disks=$disks; pending_reboot=$pending; stopped_auto_services=$svc } | ConvertTo-Json -Depth 4
