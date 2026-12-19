# windows-winrm-ops-agent

Lets an AI agent operate Windows servers over **WinRM (PowerShell remoting, HTTPS 5986)** with **DPAPI-encrypted saved credentials**: run commands, collect a health snapshot, flag problems.

> Hostnames and numbers in `data/` are **sample data**.

## Architecture
```mermaid
flowchart LR
  A[AI agent] --> B[connect.ps1<br/>Invoke-Command]
  B -->|WinRM HTTPS 5986| C[Windows server 1]
  B -->|WinRM HTTPS 5986| D[Windows server N]
  B --> E[(DPAPI credential store<br/>Export-Clixml)]
  C & D -->|JSON| F[report.py]
  F --> G[Markdown health table]
```

## Workflow
```mermaid
sequenceDiagram
  participant U as User
  participant Ag as Agent
  participant PS as PowerShell remoting
  participant S as Windows server
  U->>Ag: "check all Windows servers"
  Ag->>PS: Import-Clixml credential
  PS->>S: run health.ps1 (TLS)
  S-->>PS: JSON snapshot
  PS-->>Ag: JSON
  Ag->>Ag: report.py applies thresholds
  Ag-->>U: table + flagged servers
```

## Sample fleet: memory use %
```mermaid
xychart-beta
  title "Memory used % (sample)"
  x-axis [WIN-APP01, WIN-DB02, WIN-RDS03]
  y-axis "%" 0 --> 100
  bar [61.2, 93.8, 72]
```

## Run the demo
```bash
uv run src/report.py
```
```
| Host | Mem % | Uptime d | Status |
| WIN-DB02 | 93.8 | 97.0 | disk C: 9.1% free; memory 93.8%; pending reboot; uptime 97.0d; service SQLWriter stopped |
```

## Checks & thresholds
| Check | Flag when |
|---|---|
| Disk free | < 15 % |
| Memory | > 90 % |
| Pending reboot | registry markers present |
| Uptime | > 60 days |
| Auto services | any stopped |

## Layout
`src/health.ps1` (remote collector) · `src/connect.ps1` (credential + remoting) · `src/report.py` (analysis)
