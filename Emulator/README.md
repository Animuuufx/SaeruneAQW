# Saerune Rust Emulator

This is a clean Rust implementation. It does not depend on or port the abandoned Java emulator.

## Current implementation

- Tokio-based asynchronous TCP listener.
- SmartFoxServer 1.x system-message framing for version check, random-key request, login, ping, room-list, auto-join and logout actions.
- Flash socket policy response on the configured game TCP port.
- Reads the login username from the client format SPIDER#0001~username~clientVersion.
- Validates the supplied game token against the Laravel users and game_sessions tables. Only its SHA-256 hash is queried; the plaintext token is never logged or stored by the emulator.
- Checks account active state and session expiry, and updates last_seen_at while connected.
- Reads client version and asset-slot settings from Laravel's game_settings table.
- Tracks authenticated online connections in process memory.
- HTTP /healthz and /readyz endpoints.

The ActionScript client source is the protocol reference. The relevant client behavior is in Sources/Game4000r10/Game.as: it connects to a SmartFox server, logs into zone_master, uses the SPIDER#0001 client marker and sends its game extension messages through zm. Its firstJoin request is handled and logged by this initial server foundation.

## Not implemented yet

This is the first emulator milestone, not a complete playable AQW server. The following need protocol captures and dedicated handlers before the original client can enter and play in a map:

- Initial character selection and character-state payload.
- Room/map bootstrap, avatar and monster spawning.
- Movement, cell/pad validation and area synchronization.
- Chat, friends, guilds and parties.
- Combat, skills, cooldowns, drops, quests and rewards.
- Inventory, bank, shops, equipment and persistence handlers.
- Reconnection, duplicate-session policy and production monitoring.

Unknown gameplay extension messages are intentionally logged rather than receiving fabricated success packets. The emulator must not grant items, currency or progress until the relevant server-side validation and database transaction handlers exist.

## Requirements

- Rust stable toolchain (Rust 1.85 or newer; use the latest stable).
- MySQL database used by the Laravel website.
- Laravel migrations applied and website database seeded.

## Local setup (Windows)

1. Open this folder.
2. Run setup.bat.
3. Edit .env and set DATABASE_URL to the same database used by Website.
4. Keep EMU_TCP_BIND aligned with the host and port of the enabled realm in the website admin panel.
5. Run run.bat.

Example local database URL:

    mysql://root:password@127.0.0.1:3306/saerune_aqw

The emulator does not create or modify the Laravel schema. Run the website migrations and seeders through the existing Website scripts.

## Environment

- DATABASE_URL: MySQL connection string for the Laravel database.
- EMU_TCP_BIND: SmartFox-compatible TCP listener, default 0.0.0.0:5588.
- EMU_HTTP_BIND: health endpoint listener, default 127.0.0.1:8081.
- SFS_ZONE: expected client zone, default zone_master.
- SFS_EXTENSION: extension identifier, default zm.
- SFS_CLIENT_TOKEN: client marker, default SPIDER#0001.
- SFS_API_VERSION: version returned by the client's SmartFox API handshake, default 166. Verify this against a packet capture from the exact client build.
- FLASH_POLICY_DOMAIN: allowed Flash origin in the socket policy response. Use the website/game domain in production instead of *.

Health endpoints:

- GET http://127.0.0.1:8081/healthz
- GET http://127.0.0.1:8081/readyz

Build and test:

    cargo fmt --all
    cargo test
    cargo build --release

## Important protocol note

The SmartFox API version and byte-level framing should be verified against a live connection from the bundled Flash client. This foundation accepts null-terminated server frames and the known argument-free firstJoin frame; later extension messages should be added only after confirming their exact packet boundaries and payloads. Do not expose the emulator TCP port publicly until the firewall, Flash origin policy and session limits are configured.
