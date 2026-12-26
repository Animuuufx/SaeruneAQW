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
        $storedClient = (string) GameSetting::valueFor('sFile', '');
        $clientFile = $this->existingFile('sFile', config('game.client_file'));

        // The imported legacy values refer to SWFs that are not shipped with
        // this Saerune build. Use the current build's metadata when that happens.
        $usingCurrentClientFallback = $storedClient === '' || $clientFile !== $storedClient;

        return response()->json([
            'sFile' => $clientFile,
            'sVersion' => $usingCurrentClientFallback
                ? config('game.client_version')
                : GameSetting::valueFor('sVersion', config('game.client_version')),
            'sTitle' => $usingCurrentClientFallback
                ? config('game.title')
                : GameSetting::valueFor('sTitle', config('game.title')),
            'sBG' => $this->existingFile('sBG', config('game.background_file'), 'title/'),
            'isEU' => (string) config('game.is_eu', 'false'),
            'sLoginURL' => url('/api/login/now'),
        ]);
    }

    public function clientVars(): JsonResponse
    {
        $data = [
            'sVersion' => $this->effectiveClientVersion(),
            'sAssets' => $this->existingFile('sAssets', config('game.assets_file'), 'Interface/Assets/'),
            'gMenu' => $this->existingFile('gMenu', config('game.game_menu_file')),
            'sBook' => $this->existingFile('sBook', config('game.book_file')),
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

        // Keep asset paths aligned with actual files shipped in this build.
        $data['sAssets'] = $this->existingFile('sAssets', config('game.assets_file'), 'Interface/Assets/');
        $data['gMenu'] = $this->existingFile('gMenu', config('game.game_menu_file'));
        $data['sBook'] = $this->existingFile('sBook', config('game.book_file'));
        $data['sVersion'] = $this->effectiveClientVersion();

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

    private function effectiveClientVersion(): string
    {
        $storedClient = (string) GameSetting::valueFor('sFile', '');
        $clientFile = $this->existingFile('sFile', config('game.client_file'));

        if ($storedClient === '' || $clientFile !== $storedClient) {
            return (string) config('game.client_version');
        }

        return (string) GameSetting::valueFor('sVersion', config('game.client_version'));
    }

    private function existingFile(string $key, mixed $fallback, string $directory = ''): string
    {
        $stored = trim((string) GameSetting::valueFor($key, ''));

        if ($stored === '' || str_contains($stored, '..') || str_contains($stored, '\\')) {
            return (string) ($fallback ?? '');
        }

        $base = realpath(public_path('gamefiles'));
        $candidate = realpath(public_path('gamefiles/'.trim($directory, '/').($directory !== '' ? '/' : '').$stored));

        if ($base === false || $candidate === false || !is_file($candidate)) {
            return (string) ($fallback ?? '');
        }

        $allowedPrefix = rtrim($base, DIRECTORY_SEPARATOR).DIRECTORY_SEPARATOR;

        if (!str_starts_with($candidate, $allowedPrefix)) {
            return (string) ($fallback ?? '');
        }

        return $stored;
    }
}
