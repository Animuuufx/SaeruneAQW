<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\GameSetting;
use Illuminate\Http\JsonResponse;

class GameConfigController extends Controller
{
    public function gameVersion(): JsonResponse
    {
        return response()->json([
            'sFile' => GameSetting::valueFor('client_file', config('game.client_file')),
            'sVersion' => GameSetting::valueFor('client_version', config('game.client_version')),
            'sTitle' => GameSetting::valueFor('title', config('game.title')),
            'sBG' => GameSetting::valueFor('background_file', config('game.background_file')),
            'isEU' => (string) GameSetting::valueFor('is_eu', config('game.is_eu')),
            'sLoginURL' => url('/api/login/now'),
        ]);
    }

    public function clientVars(): JsonResponse
    {
        return response()->json([
            'sVersion' => GameSetting::valueFor('client_version', config('game.client_version')),
            'sAssets' => GameSetting::valueFor('assets_file', config('game.assets_file')),
            'gMenu' => GameSetting::valueFor('game_menu_file', config('game.game_menu_file')),
            'sBook' => GameSetting::valueFor('book_file', config('game.book_file')),
            'sMap' => GameSetting::valueFor('map_ui_file', config('game.map_ui_file')),
            'iMaxBagSlots' => (int) GameSetting::valueFor('max_bag_slots', config('game.max_bag_slots')),
            'iMaxBankSlots' => (int) GameSetting::valueFor('max_bank_slots', config('game.max_bank_slots')),
            'iMaxHouseSlots' => (int) GameSetting::valueFor('max_house_slots', config('game.max_house_slots')),
            'iMaxFriends' => (int) GameSetting::valueFor('max_friends', config('game.max_friends')),
            'iMaxLoadoutSlots' => (int) GameSetting::valueFor('max_loadout_slots', config('game.max_loadout_slots')),
        ]);
    }

    public function bookLore(): JsonResponse
    {
        $raw = (string) GameSetting::valueFor('book_lore_json', '{}');
        $data = json_decode($raw);

        return response()->json(json_last_error() === JSON_ERROR_NONE ? $data : new \stdClass());
    }

    public function travelMap(): JsonResponse
    {
        $raw = (string) GameSetting::valueFor('travel_map_json', '{"maps":[]}');
        $data = json_decode($raw);

        return response()->json(json_last_error() === JSON_ERROR_NONE ? $data : (object) ['maps' => []]);
    }
}
