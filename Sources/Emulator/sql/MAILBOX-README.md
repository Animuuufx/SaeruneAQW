# Saerune mailbox setup

## 1. Install the table

In phpMyAdmin, select the existing `saerune` game database, open the **Import** tab, and import `mailbox.sql`.

The script only creates the new `users_mail` table if it does not already exist. It does not modify player accounts, inventory, or existing mail data.

## 2. Update the emulator

Stop the SmartFoxServer emulator, pull the latest `main` branch, and restart it. The compiled Java 8 mailbox classes are included under `Emulator/Server/javaExtensions`; you do not need to compile them manually.

## 3. Publish the client

Open `Sources/Game4000r10/Game4000r10.fla` in Adobe Animate, publish a new `Game4000r10.swf`, and replace `Website/public/gamefiles/Game4000r10.swf`. Increment the client version used by the loader/game settings so the browser does not reuse the cached SWF.

The client starts its mailbox after self-character initialization and loads the first page from the SmartFox extension.

## 4. Send mail in game

These commands are restricted to accounts recognized by the emulator as administrators.

- `/mail PlayerName|Subject|Body`
- `/mailall Subject|Body`

Optional reward attachments can be added as a fourth field for `/mail`, or a third field for `/mailall`:

```text
/mail Animu|Welcome|Thanks for joining Saerune!|gold:1000,ac:25
/mailall Weekend Bonus|Thanks for playing!|gold:500,xp:250
/mail Animu|A gift for you|Enjoy this item.|item:123:1
/mail Animu|Faction reward|Keep earning reputation.|rep:2:500
```

Reward tokens supported by the mail handler:

- `gold:amount`
- `ac:amount`
- `xp:amount`
- `cp:amount`
- `rep:factionId:amount`
- `item:itemId:quantity`

Item rewards must reference an item loaded by the emulator and cannot be temporary items. Item claims are checked against inventory/house capacity and stack limits. Claim handling is tied to the receiving character's database ID, so another player cannot read or claim that letter.
