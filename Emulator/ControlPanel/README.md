# Saerune Emulator Control Panel

A Windows desktop control panel for the existing SmartFoxServer 1.6.6 / Java emulator. It does not replace the emulator or change the MySQL schema.

## Features

- Live log view and player count.
- Start, restart, and shut down the emulator.
- Send an in-game broadcast to all connected players.
- Refresh in-memory cache data: all, achievements, items/classes, maps/monsters, quests, shops, enhancements, or server settings.
- Clear the visible log, export the current view, and open the server folder.

## Quick start

1. Pull the latest `main` branch:
   ```bat
   git pull origin main
   ```
2. Start `Emulator\ControlPanel\Start-Control-Panel.bat`.
3. Click **START SERVER**. The panel will connect when SmartFoxServer and the Saerune extension are ready.

The control panel integration is already wired into `Suck_MElator.java` and `Emulator\Server\start.bat`. The original files are preserved as:

- `Sources\Emulator\src\aqworlds\Suck_MElator.java.controlpanel.bak`
- `Emulator\Server\start.bat.controlpanel.bak`

The updated extension class is built by the included GitHub Actions workflow and committed to `Emulator\Server\javaExtensions`. After the workflow finishes, pull `main` again if you do not yet have the latest compiled class files.

If your repository's Actions settings prevent the workflow from committing binaries, download the `saerune-admin-control-classes` artifact from the workflow run and extract it into `Emulator\Server\javaExtensions`.

## Optional local build

The included `Emulator\ControlPanel\Install-Control-Panel.bat` verifies the integration and can compile it locally. Local compilation requires `javac.exe` from a Java JDK 8 or newer on `PATH`. The bundled `Emulator\jre` is a runtime and does not include the compiler.

You can run the build directly:

```bat
Sources\Emulator\build-admin-extension.bat
```

The build targets Java 8 bytecode to remain compatible with the bundled runtime.

## Server controls

**Broadcast** sends plain text to everyone currently connected.

**Restart** and **Shutdown** show a five-second countdown, send the game's logout warning, mark the server offline in the database, then restart or exit the emulator. Restart relaunches the existing `start.bat` from the server directory.

**Clear / Refresh Selected Cache** reloads the emulator's in-memory objects from MySQL. It does not delete database records. Refreshing all caches may briefly affect gameplay.

There is intentionally no database wipe or player-data deletion button.

**Clear view** only clears the text shown in this GUI. It does not remove or truncate log files.

## Logs

The panel tails the latest SmartFoxServer `smartfox_log_*.txt` file (or a log under `Emulator\Server\logs`). When the server is started from the panel, it also captures console stdout/stderr to `Emulator\Server\control-panel-console.log`, including output that does not go through the file logger.

The panel does not change SmartFoxServer's configured logging level.

## Security

The extension starts an authenticated control listener on **127.0.0.1:5593 only**. It does not bind to your LAN address or public network interface. On first startup it generates a random 256-bit key at:

```text
Emulator\Server\conf\admin-control.key
```

The key is ignored by Git. Do not share or commit it. The GUI reads it locally and never asks for your game password or MySQL password. The normal game port remains **5588**.
