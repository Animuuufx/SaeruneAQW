# Saerune Website

Laravel 13 website and HTTP API foundation for the new Saerune project. The Flash sources are retained as protocol references. This application does not port or depend on the old Java emulator.

## Requirements

- PHP 8.3 or newer (PHP 8.5 is supported by Laravel 13).
- Composer 2.
- MySQL or MariaDB with InnoDB and utf8mb4.
- PHP extensions required by Laravel, including pdo_mysql, mbstring, openssl, fileinfo, tokenizer, xml, and curl.

## Local Windows setup

1. Create a MySQL database named saerune_aqw (or change DB_DATABASE in .env).
2. Run setup.bat from this folder. It installs Composer dependencies, creates .env if missing, and generates the application key.
3. Edit .env and enter the local database username/password and correct APP_URL.
4. Run migrate.bat once the database settings are correct.
5. Point the IIS site at this folder's public directory. IIS URL Rewrite is required for the supplied public/web.config.
6. Keep public/gamefiles as the destination for the compiled client and game assets.

The setup scripts do not drop databases or remove existing files. Migrations only create the new Saerune tables.

## Included features

- Public homepage, news archive/article pages, wiki placeholder, and play-status page.
- Account registration, username/email login, logout, and account dashboard.
- Staff levels: 40 moderator, 60 administrator, 100 owner.
- News publishing for administrator-level staff.
- MySQL migrations for users, characters, game sessions, game servers, game settings, and news posts.
- An owner promotion command for the first staff account.

After creating your first web account, run: php artisan saerune:grant-owner YOUR_USERNAME

Email verification and password-reset screens are intentionally not included in this first pass.

## Flash client HTTP API

| Method | Endpoint | Purpose |
|---|---|---|
| GET | /api/data/gameversion | Loader version, client file, title, background, login URL |
| POST | /api/login/now | Form fields user, pass, option; returns login, servers, and polldata JSON |
| GET | /api/data/clientvars | Client settings and slot limits |
| GET | /api/data/booklore | Book of Lore JSON data placeholder |
| GET | /api/data/travelmap | Travel map JSON data placeholder |
| POST | /api/char/{operation} | Authenticated character HTTP operations; bank currently returns an empty array |

Character HTTP requests use headers ccid (character ID) and token (game-login token). The API stores only a SHA-256 hash of the returned token.

The login response server objects use the client-observed field names sName, sIP, and iPort. The seeded development realm is disabled. Enable it only after the actual TCP game server is listening at its configured host and port.

## Existing client assets

The API defaults point to the files currently present in public/gamefiles: Game4000r10.swf, title/Generic2.swf, and Interface/Assets/Assets_20261124.swf. The repository does not currently contain the separate Book of Lore SWF or map UI SWF; GAME_BOOK_FILE and GAME_MAP_UI_FILE are therefore left blank until those assets are added. Book-of-Lore and travel-map JSON are empty placeholders until their data is prepared.

## Current boundary

This is the website/account/HTTP API layer. It does not implement the SmartFox TCP game server, gameplay, character creation, inventory, shops, quests, or bank storage yet. Those services will be implemented independently against the original client protocol.
