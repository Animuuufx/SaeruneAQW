# Saerune Website

Laravel 13 website and HTTP API for Saerune. The website connects directly to the same MySQL database used by the Java SmartFox emulator.

## Requirements

- PHP 8.5 (the current local project uses PHP 8.5.13).
- Composer 2.
- MySQL Community Server 26.10.0.
- PHP extensions used by Laravel, including pdo_mysql, mbstring, openssl, fileinfo, tokenizer, xml, and curl.

## Local Windows setup

1. Import the repository's `aqworlds_mysql_26_10_fixed.sql` file into MySQL. It creates/selects the database named `saerune` and installs the game tables required by the emulator.
2. Run `setup.bat` from this folder. It installs Composer dependencies, creates `.env` if missing, and generates the application key.
3. Open `.env` and set `DB_DATABASE=saerune`. Set `DB_HOST`, `DB_PORT`, `DB_USERNAME`, and `DB_PASSWORD` to the same MySQL connection details used by `Emulator/Server/conf/aqworld.conf`.
4. Run `migrate.bat`. The website migrations verify the imported game tables and create the website-only `news_posts` table. They do not replace or recreate the emulator's tables.
5. Point the IIS site at this folder's `public` directory. IIS URL Rewrite is required for the supplied `public/web.config`.
6. Keep the compiled game client and SWF assets in `public/gamefiles`.

The setup and migration scripts do not drop or truncate the game database. Do not run `php artisan migrate:fresh` against the live Saerune database.

## Database integration

The imported SQL schema is the source of truth for game data. The website maps Laravel-facing attributes onto the existing legacy columns:

| Website feature | Existing MySQL table | Existing columns |
|---|---|---|
| Website registration and login | `users` | `id`, `Name`, `Hash`, `Email`, `Access`, `ActivationFlag` |
| Player profile | `users` | `Level`, `Gold`, `Coins`, `Gender`, `DateCreated`, `LastLogin` |
| Staff permissions | `users` | `Access` (40 moderator, 60 administrator, 100 owner) |
| Realm list and status | `servers` | `Name`, `IP`, `Port`, `Status`, `Online`, `Count`, `MOTD` |
| Loader/client settings | `settings_login` | `name`, `value`, `location` |
| Website news | `news_posts` | Website-only table created by Laravel migration |

The game schema stores the player and character in one `users` record. This website therefore does not create separate `characters`, `game_sessions`, `game_servers`, or `game_settings` tables. Player management reads and updates the real game account row. Realm management reads and updates `servers`; the Java emulator's startup/shutdown logic also updates its `Online` and `Count` fields. Client configuration reads and writes the matching `settings_login` rows.

The `settings_login` database already contains values from the imported game dump. The website preserves existing values when seeding and only inserts missing defaults. Review **Admin → Game settings** after setup and update the loader SWF, assets, title, and version to match the files currently in `public/gamefiles`.

## Website features

- Public homepage, news archive/article pages, wiki placeholder, and play page.
- Account registration using the legacy `users` table.
- Username/email login using the existing bcrypt password hash in `users.Hash`.
- Staff levels: 40 moderator, 60 administrator, 100 owner.
- News publishing and staff administration.
- Player account editing, activation/suspension, and password resets.
- Realm configuration against the existing `servers` table.
- Loader/game setting management against the existing `settings_login` table.

Email verification and password-reset email workflows are intentionally not included in this first pass.

## Game login and Java emulator compatibility

The Flash client posts `user` and `pass` to `/api/login/now`. Laravel verifies the submitted password against the bcrypt hash in `users.Hash`. On success, the endpoint returns that exact stored hash as `login.sToken`.

This is required by the included Java emulator: its SmartFox login handler queries `users` using both `Name` and `Hash`. A random website-only session token would not authenticate against the emulator. The website does not store a separate game session table.

The login response's server list is sourced from `servers`. Rows with `Status >= 2` are offered to the game client; the Java extension updates `Online` and `Count` while running. Server addresses and ports are the actual values from that table.

## HTTP API

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/data/gameversion` | Loader file, version, title, background, login URL from `settings_login` |
| POST | `/api/login/now` | Authenticate against `users`, return the existing bcrypt hash token and enabled realms |
| GET | `/api/data/clientvars` | Game variables from `settings_login` |
| GET | `/api/data/booklore` | Empty Book of Lore JSON placeholder until its content is added |
| GET | `/api/data/travelmap` | Empty travel-map placeholder |
| POST | `/api/char/{operation}` | Limited account-authenticated HTTP operations; `bank` currently returns an empty array |

Character API requests use headers `ccid` (the legacy user/character ID) and `token` (the same value returned as `login.sToken`). The endpoint validates both against the `users` row. Gameplay data operations still belong to the Java emulator.

## Creating the first owner account

1. Register through the website.
2. In the Website folder, promote the account using the project's owner-grant command, if installed in the current build, or update that row's `Access` to `100` in phpMyAdmin.

Do not share owner access. Administrators cannot grant staff permissions; only an owner can assign access levels 0, 40, 60, or 100. Keep at least one active owner account.

## Tests

Run from the Website folder after `composer install`:

`php artisan test`

The feature test suite uses an in-memory SQLite fixture with the same legacy table names and columns used by the website layer. It does not connect to or modify your MySQL database.

## Current boundary

This update connects the website/account/HTTP API to the imported game schema and Java emulator login flow. It does not port gameplay into Laravel: movement, combat, inventory, shops, quests, banks, and in-world character actions remain owned by the Java SmartFox emulator.
