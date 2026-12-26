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
            'sFile' => GameSetting::valueFor('sFile', config('game.client_file')),
            'sVersion' => GameSetting::valueFor('sVersion', config('game.client_version')),
            'sTitle' => GameSetting::valueFor('sTitle', config('game.title')),
            'sBG' => GameSetting::valueFor('sBG', config('game.background_file')),
            'isEU' => (string) config('game.is_eu', 'false'),
            'sLoginURL' => url('/api/login/now'),
        ]);
    }

    public function clientVars(): JsonResponse
    {
        return response()->json([
            'sVersion' => GameSetting::valueFor('sVersion', config('game.client_version')),
            'sAssets' => GameSetting::valueFor('sAssets', config('game.assets_file')),
            'gMenu' => GameSetting::valueFor('gMenu', config('game.game_menu_file')),
            'sBook' => GameSetting::valueFor('sBook', config('game.book_file')),
            'iMaxBagSlots' => (int) GameSetting::valueFor('iMaxBagSlots', config('game.max_bag_slots')),
            'iMaxBankSlots' => (int) GameSetting::valueFor('iMaxBankSlots', config('game.max_bank_slots')),
            'iMaxHouseSlots' => (int) GameSetting::valueFor('iMaxHouseSlots', config('game.max_house_slots')),
            'iMaxFriends' => (int) GameSetting::valueFor('iMaxFriends', config('game.max_friends')),
            'iMaxLoadoutSlots' => (int) GameSetting::valueFor('iMaxLoadoutSlots', config('game.max_loadout_slots')),
        ]);
    }

    public function bookLore(): JsonResponse
    {
        // No Book of Lore JSON table exists in the game database yet.
        return response()->json(new \stdClass());
    }

    public function travelMap(): JsonResponse
    {
        // Travel-map JSON is a website/client asset placeholder, not a login setting.
        return response()->json((object) ['maps' => []]);
    }
}
