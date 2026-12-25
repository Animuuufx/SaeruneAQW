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

## Website features

- Public homepage, news archive/article pages, wiki placeholder, and play-status page.
- Account registration, username/email login, logout, and account dashboard.
- Staff levels: 40 moderator, 60 administrator, 100 owner.
- News publishing and staff administration.
- MySQL migrations for users, characters, game sessions, game servers, game settings, and news posts.
- Regression tests for administration permissions, game settings, realm configuration, and player session revocation.

Email verification and password-reset email flows are intentionally not included in this first pass.

## First owner account

1. Create your normal account through the website.
2. From the Website folder, run:

   `php artisan saerune:grant-owner YOUR_USERNAME`

The command promotes that existing account to access level 100. Do not share owner access. Only owners can grant or remove staff access levels.

## Staff area

Open `/admin` while signed in with a staff account.

- Moderators (40) can view the staff overview.
- Administrators (60) can manage player accounts below their own access level, edit game settings, manage game realms, and publish news.
- Owners (100) can also assign access levels 0, 40, 60, and 100.

Player management includes username/email edits, account suspension/reactivation, and optional password changes. Suspending an account or changing its password revokes that player's active game sessions. Suspended website sessions are signed out when they make their next authenticated or guest-page request. Administrators cannot modify accounts at their own or higher access level. An owner cannot remove the last active owner.

Game settings are stored in `game_settings` and are the live source for `/api/data/gameversion` and `/api/data/clientvars`. The JSON fields are validated before saving. SWF paths are relative to `public/gamefiles`; parent-directory traversal is rejected.

Realm management controls the name, TCP host, port, login-list availability, display order, and manual website status. Enabling a realm exposes its configured TCP host and port in the game-login response. The online flag is currently manual; it is not a live socket health check.

## Tests

Run from the Website folder after `composer install`:

`php artisan test`

The PHPUnit configuration uses an in-memory SQLite database, so the test suite does not need to touch your MySQL database.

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

The API defaults point to the files currently present in public/gamefiles: Game4000r10.swf, title/Generic2.swf, Interface/Assets/Assets_20261124.swf, and dynamic-gameMenu-17Jan22.swf. The clientvars response includes the gMenu path because the Flash client loads this menu separately. The repository does not currently contain the separate Book of Lore SWF or map UI SWF; those settings are left blank until the assets are added. Book-of-Lore and travel-map JSON are empty placeholders until their data is prepared.

## Current boundary

This is the website/account/HTTP API layer. It does not implement the SmartFox TCP game server, gameplay, character creation, inventory, shops, quests, or bank storage yet. Those services will be implemented independently against the original client protocol.
