<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $settings = [
            'sFile' => [config('game.client_file'), 'loader'],
            'sVersion' => [config('game.client_version'), 'loader'],
            'sTitle' => [config('game.title'), 'loader'],
            'sBG' => [config('game.background_file'), 'loader'],
            'sAssets' => [config('game.assets_file'), 'game'],
            'gMenu' => [config('game.game_menu_file'), 'game'],
            'sBook' => [config('game.book_file'), 'game'],
            'iMaxBagSlots' => [(string) config('game.max_bag_slots'), 'game'],
            'iMaxBankSlots' => [(string) config('game.max_bank_slots'), 'game'],
            'iMaxHouseSlots' => [(string) config('game.max_house_slots'), 'game'],
            'iMaxFriends' => [(string) config('game.max_friends'), 'game'],
            'iMaxLoadoutSlots' => [(string) config('game.max_loadout_slots'), 'game'],
        ];

        foreach ($settings as $name => [$value, $location]) {
            $exists = DB::table('settings_login')->where('name', $name)->exists();

            if (!$exists) {
                DB::table('settings_login')->insert([
                    'name' => $name,
                    'value' => (string) ($value ?? ''),
                    'location' => $location,
                ]);
            }
        }

        if (!DB::table('servers')->exists()) {
            DB::table('servers')->insert([
                'Name' => 'Saerune',
                'IP' => env('GAME_SERVER_HOST', '127.0.0.1'),
                'Online' => 0,
                'Status' => filter_var(env('GAME_SERVER_ENABLED', false), FILTER_VALIDATE_BOOL) ? 2 : 1,
                'Upgrade' => 0,
                'Chat' => 2,
                'Count' => 0,
                'Level' => 1,
                'Max' => 500,
                'MOTD' => 'Welcome to Saerune.',
                'Port' => (int) env('GAME_SERVER_PORT', 5588),
            ]);
        }
    }
}
