<?php

namespace Database\Seeders;

use App\Models\GameServer;
use App\Models\GameSetting;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $defaults = [
            'title' => config('game.title'),
            'client_file' => config('game.client_file'),
            'client_version' => config('game.client_version'),
            'background_file' => config('game.background_file'),
            'is_eu' => config('game.is_eu'),
            'assets_file' => config('game.assets_file'),
            'game_menu_file' => config('game.game_menu_file'),
            'book_file' => config('game.book_file'),
            'map_ui_file' => config('game.map_ui_file'),
            'max_bag_slots' => (string) config('game.max_bag_slots'),
            'max_bank_slots' => (string) config('game.max_bank_slots'),
            'max_house_slots' => (string) config('game.max_house_slots'),
            'max_friends' => (string) config('game.max_friends'),
            'max_loadout_slots' => (string) config('game.max_loadout_slots'),
            'book_lore_json' => '{}',
            'travel_map_json' => '{"maps":[]}',
        ];

        foreach ($defaults as $key => $value) {
            GameSetting::query()->firstOrCreate(
                ['key' => $key],
                ['value' => (string) $value, 'group_name' => 'game']
            );
        }

        GameServer::query()->firstOrCreate(
            ['name' => 'Development Realm'],
            [
                'host' => env('GAME_SERVER_HOST', '127.0.0.1'),
                'port' => (int) env('GAME_SERVER_PORT', 5588),
                'is_enabled' => filter_var(env('GAME_SERVER_ENABLED', false), FILTER_VALIDATE_BOOL),
                'is_online' => false,
                'maintenance_message' => 'The game server is not configured yet.',
                'display_order' => 0,
            ]
        );
    }
}
