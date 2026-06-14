# Windows Service Manager

A lightweight GUI tool to manage Windows services: start/stop, change startup type, safe test-disable with auto-rollback, and apply presets. Built as a single PowerShell script with zero dependencies.

## Features

- **Service Management** — Start, Stop, Restart, change StartType (Auto/Manual/Disabled)
- **Safe Disable Test** — Temporarily disable a service for 4 minutes with auto-rollback if unconfirmed
- **Presets** — Predefined configurations: Maximum Performance, Gaming, Security, Audio, WiFi, Developer, Battery Saver, Printing, Bare Minimum
- **User Presets** — Save/import/export custom service configurations
- **Max Enable** — Enable all services at once for troubleshooting
- **Optimize** — Find long-unused services and disable them safely
- **History** — Every change tracked (JSON + Registry dual-write)
- **i18n** — English + Russian built-in, extensible via `lang/` folder
- **Detailed Descriptions** — Every Windows service explained: purpose, risk if disabled, resource usage, safety rating

## Requirements

- Windows 7 / 8 / 10 / 11
- **Run as Administrator** (required for service management)

## Usage

```powershell
# Download and run
powershell -ExecutionPolicy Bypass -File service-manager.ps1
```

Or right-click → "Run with PowerShell (Admin)".

## Presets

| Preset | Purpose |
|--------|---------|
| 🚀 Maximum Performance | Disable non-essential services |
| 🔒 Maximum Security | Force all security services on |
| 🖨 Printing | Enable print-related services |
| 🔊 Audio Production | Prioritize audio services |
| 📡 WiFi / Network | Force all network services on |
| 🎮 Gaming | Kill background services |
| 💻 Developer | Keep dev tools running |
| 🔋 Battery Saver | Aggressive power saving |
| ⚙️ Bare Minimum | Only boot-essential services |
| 🔄 Default Windows | Restore Microsoft defaults |

## Translations

Add your language by creating `lang/<code>.ps1`:

```powershell
$script:i18n_extra['de'] = @{
    'app_title' = 'Windows-Dienstverwaltung'
    # ... copy all keys from the 'en' section in service-manager.ps1
}
```

## License

MIT
