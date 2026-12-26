<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\GameSetting;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class GameSettingsController extends Controller
{
    private const DEFINITIONS = [
        'loader' => [
            'sTitle' => ['label' => 'Game title', 'rules' => 'required|string|max:50'],
            'sFile' => ['label' => 'Client SWF filename', 'rules' => 'required|string|max:50|regex:/^[A-Za-z0-9._-]+$/'],
            'sVersion' => ['label' => 'Client version', 'rules' => 'required|string|max:50'],
            'sBG' => ['label' => 'Title background filename', 'rules' => 'required|string|max:50|regex:/^[A-Za-z0-9._-]+$/'],
        ],
        'game' => [
            'sAssets' => ['label' => 'Interface assets SWF filename', 'rules' => 'required|string|max:50|regex:/^[A-Za-z0-9._-]+$/'],
            'gMenu' => ['label' => 'Game menu SWF filename', 'rules' => 'nullable|string|max:50|regex:/^[A-Za-z0-9._-]*$/'],
            'sBook' => ['label' => 'Book of Lore path', 'rules' => 'nullable|string|max:50'],
            'iMaxBagSlots' => ['label' => 'Maximum bag slots', 'rules' => 'required|integer|min:1|max:500'],
            'iMaxBankSlots' => ['label' => 'Maximum bank slots', 'rules' => 'required|integer|min:1|max:1000'],
            'iMaxHouseSlots' => ['label' => 'Maximum house slots', 'rules' => 'required|integer|min:1|max:500'],
            'iMaxFriends' => ['label' => 'Maximum friends', 'rules' => 'required|integer|min:1|max:1000'],
            'iMaxLoadoutSlots' => ['label' => 'Maximum loadout slots', 'rules' => 'required|integer|min:1|max:100'],
        ],
    ];

    public function index()
    {
        $groups = [];

        foreach (self::DEFINITIONS as $group => $definitions) {
            foreach ($definitions as $key => $definition) {
                $groups[$group][] = [
                    'key' => $key,
                    'label' => $definition['label'],
                    'type' => str_starts_with($key, 'iMax') ? 'number' : 'text',
                    'value' => $this->currentValue($key),
                ];
            }
        }

        return view('admin.settings.index', compact('groups'));
    }

    public function update(Request $request)
    {
        $allowedKeys = collect(self::DEFINITIONS)->flatMap(fn ($fields) => array_keys($fields))->all();
        $rules = ['settings' => ['required', 'array:'.implode(',', $allowedKeys)]];

        foreach (self::DEFINITIONS as $definitions) {
            foreach ($definitions as $key => $definition) {
                $rules["settings.{$key}"] = $definition['rules'];
            }
        }

        $data = $request->validate($rules);
        $settings = $data['settings'];

        foreach (self::DEFINITIONS as $group => $definitions) {
            foreach ($definitions as $key => $definition) {
                $location = $group === 'loader' ? 'loader' : 'game';

                DB::table('settings_login')->updateOrInsert(
                    ['name' => $key],
                    ['value' => (string) ($settings[$key] ?? ''), 'location' => $location]
                );
            }
        }

        return redirect()->route('admin.settings.index')->with('status', 'Game settings saved.');
    }

    private function currentValue(string $key): mixed
    {
        $stored = (string) GameSetting::valueFor($key, '');
        $fallback = $this->fallbackFor($key);

        $paths = [
            'sFile' => '',
            'sBG' => 'title/',
            'sAssets' => 'Interface/Assets/',
            'gMenu' => '',
            'sBook' => '',
        ];

        if (array_key_exists($key, $paths)) {
            $file = $stored;
            $path = public_path('gamefiles/'.$paths[$key].$file);

            if ($file === '' || str_contains($file, '..') || str_contains($file, '\\') || !is_file($path)) {
                return $fallback;
            }
        }

        if (in_array($key, ['sTitle', 'sVersion'], true)) {
            $storedClient = (string) GameSetting::valueFor('sFile', '');
            $clientPath = public_path('gamefiles/'.$storedClient);

            if ($storedClient === '' || str_contains($storedClient, '..') || !is_file($clientPath)) {
                return $fallback;
            }
        }

        return $stored !== '' ? $stored : $fallback;
    }

    private function fallbackFor(string $key): mixed
    {
        return match ($key) {
            'sFile' => config('game.client_file'),
            'sVersion' => config('game.client_version'),
            'sTitle' => config('game.title'),
            'sBG' => config('game.background_file'),
            'sAssets' => config('game.assets_file'),
            'gMenu' => config('game.game_menu_file'),
            'sBook' => config('game.book_file'),
            'iMaxBagSlots' => config('game.max_bag_slots'),
            'iMaxBankSlots' => config('game.max_bank_slots'),
            'iMaxHouseSlots' => config('game.max_house_slots'),
            'iMaxFriends' => config('game.max_friends'),
            'iMaxLoadoutSlots' => config('game.max_loadout_slots'),
            default => '',
        };
    }
}
