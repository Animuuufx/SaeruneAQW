<?php

return [
    'title' => env('GAME_TITLE', 'Saerune'),
    'client_file' => env('GAME_CLIENT_FILE', 'SaeruneClient.swf'),
    'client_version' => env('GAME_CLIENT_VERSION', '1.0.0'),
    'background_file' => env('GAME_BACKGROUND_FILE', 'Generic2.swf'),
    'is_eu' => env('GAME_IS_EU', 'false'),
    'assets_file' => env('GAME_ASSETS_FILE', 'Assets_20260702.swf'),
    'book_file' => env('GAME_BOOK_FILE', 'Book.swf'),
    'start_map' => env('GAME_START_MAP', 'battleon'),
    'max_bag_slots' => (int) env('GAME_MAX_BAG_SLOTS', 30),
    'max_bank_slots' => (int) env('GAME_MAX_BANK_SLOTS', 40),
    'max_house_slots' => (int) env('GAME_MAX_HOUSE_SLOTS', 20),
    'max_friends' => (int) env('GAME_MAX_FRIENDS', 50),
    'max_loadout_slots' => (int) env('GAME_MAX_LOADOUT_SLOTS', 5),
    'discord_url' => env('DISCORD_INVITE_URL'),
];
