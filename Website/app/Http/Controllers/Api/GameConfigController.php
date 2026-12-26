<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\GameSetting;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;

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
        $data = [
            'sVersion' => GameSetting::valueFor('sVersion', config('game.client_version')),
            'sAssets' => GameSetting::valueFor('sAssets', config('game.assets_file')),
            'gMenu' => GameSetting::valueFor('gMenu', config('game.game_menu_file')),
            'sBook' => GameSetting::valueFor('sBook', config('game.book_file')),
            'iMaxBagSlots' => (int) GameSetting::valueFor('iMaxBagSlots', config('game.max_bag_slots')),
            'iMaxBankSlots' => (int) GameSetting::valueFor('iMaxBankSlots', config('game.max_bank_slots')),
            'iMaxHouseSlots' => (int) GameSetting::valueFor('iMaxHouseSlots', config('game.max_house_slots')),
            'iMaxFriends' => (int) GameSetting::valueFor('iMaxFriends', config('game.max_friends')),
            'iMaxLoadoutSlots' => (int) GameSetting::valueFor('iMaxLoadoutSlots', config('game.max_loadout_slots')),
        ];

        // Return every other configured game variable too (for example
        // sCharSelect, sLoadout, sWTSandbox, and iMaxGuildMembers).
        $stored = DB::table('settings_login')
            ->where('location', 'game')
            ->pluck('value', 'name')
            ->all();

        foreach ($stored as $key => $value) {
            $data[$key] = $value;
        }

        foreach (['iMaxBagSlots', 'iMaxBankSlots', 'iMaxHouseSlots', 'iMaxFriends', 'iMaxLoadoutSlots', 'iMaxGuildMembers'] as $key) {
            if (isset($data[$key])) {
                $data[$key] = (int) $data[$key];
            }
        }

        return response()->json($data);
    }

    public function bookLore(): JsonResponse
    {
        // No Book of Lore JSON table exists in the game database yet.
        return response()->json(new \stdClass());
    }

    public function travelMap(): JsonResponse
    {
        // Travel-map JSON is a client-data placeholder, not a settings_login row.
        return response()->json((object) ['maps' => []]);
    }
}
