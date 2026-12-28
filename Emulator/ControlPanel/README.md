# Saerune Emulator Control Panel

A Windows desktop control panel for the existing SmartFoxServer 1.6.6 / Java emulator. It does not replace the emulator or change the MySQL schema.

## Included controls

- Live view of the SmartFoxServer `smartfox_log_*.txt` log files.
- Clear the panel's visible log, export the visible log, and open the server folder.
- Start the emulator from the panel.
- Restart or shut down the emulator after a short in-game warning.
- Send an in-game broadcast to all connected players.
- Reload selected emulator caches from MySQL: all, achievements, items/classes, maps/monsters, quests, shops, enhancements, or server settings.
- Show the current connected-player count and control connection state.

## Important behavior

**Clear view** clears only the text displayed in the GUI. It does not delete or truncate server log files.

**Clear / Refresh Selected Cache** reloads the emulator's in-memory data from MySQL through the existing `World.retrieveDatabaseObject(...)` method. It does not delete database records. Refreshing all caches can briefly affect gameplay.

There is intentionally no database wipe or player-data deletion button.

## Install

1. Pull the latest `main` branch and confirm the new `Emulator\ControlPanel` and `Sources\Emulator\src\aqworlds\admin` files are present.
2. Double-click `Emulator\ControlPanel\Install-Control-Panel.bat`.
3. Read the installer summary and confirm. It backs up `Suck_MElator.java`, adds the local control listener to the extension, updates `Server\start.bat` so the hidden launch does not pause, and compiles the changed Java classes when a JDK is available.
4. Start the panel with `Emulator\ControlPanel\Start-Control-Panel.bat`.
5. Use **START SERVER**. The panel connects when the extension has finished starting.

## Java build

The local installer needs `javac.exe` from a Java JDK 8 or newer on `PATH`. The bundled `Emulator\jre` is a runtime and does not include the Java compiler. You can compile locally with:

```bat
Sources\Emulator\build-admin-extension.bat
```

If you do not have a JDK installed, the installer patches the source but leaves compilation for GitHub Actions. Commit and push the patched source and the new files to `main`. The included `.github\workflows\build-admin-control.yml` compiles the changed classes and attempts to commit them back to `main`. When it succeeds, run `git pull origin main`.

If the repository's Actions permissions do not allow the workflow to commit binary class files, download the `saerune-admin-control-classes` artifact from that workflow run and extract it into `Emulator\Server\javaExtensions`.

The build targets Java 8 bytecode for compatibility with the bundled Java 8 runtime.

## Security

The emulator extension starts an authenticated control listener on **127.0.0.1:5593 only**. It does not bind to your LAN address or public network interface. On first startup it generates a random 256-bit key at:

```text
Emulator\Server\conf\admin-control.key
```

The key is ignored by Git. Do not share or commit it. The GUI reads it locally and never asks for your game password or MySQL password. The normal game port remains **5588**.

## Log source

The panel tails the latest `Emulator\Server\smartfox_log_*.txt` file and checks `Emulator\Server\logs` as a fallback. It does not change SmartFoxServer's configured logging level.

## Recovery

The installer creates backups alongside the originals:

- `Sources\Emulator\src\aqworlds\Suck_MElator.java.controlpanel.bak`
- `Emulator\Server\start.bat.controlpanel.bak`

To remove the extension integration, stop the emulator and restore the source backup over `Suck_MElator.java`, then rebuild the original extension. The installer does not touch game data or database records.
