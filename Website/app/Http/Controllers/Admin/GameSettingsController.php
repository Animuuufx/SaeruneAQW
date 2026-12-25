<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\GameSetting;
use Illuminate\Http\Request;

class GameSettingsController extends Controller
{
    private const DEFINITIONS = [
        'client' => [
            'title' => ['label' => 'Game title', 'type' => 'text', 'rules' => 'required|string|max:80'],
            'client_file' => ['label' => 'Client SWF filename', 'type' => 'filename', 'rules' => 'required|string|max:120|regex:/^[A-Za-z0-9._-]+$/'],
            'client_version' => ['label' => 'Client version', 'type' => 'text', 'rules' => 'required|string|max:40'],
            'background_file' => ['label' => 'Title background filename', 'type' => 'filename', 'rules' => 'required|string|max:120|regex:/^[A-Za-z0-9._-]+$/'],
            'is_eu' => ['label' => 'EU mode', 'type' => 'checkbox', 'rules' => 'nullable|boolean'],
            'assets_file' => ['label' => 'Interface assets SWF filename', 'type' => 'filename', 'rules' => 'required|string|max:120|regex:/^[A-Za-z0-9._-]+$/'],
            'game_menu_file' => ['label' => 'Game menu SWF filename', 'type' => 'filename', 'rules' => 'required|string|max:120|regex:/^[A-Za-z0-9._-]+$/'],
            'book_file' => ['label' => 'Book of Lore SWF path (relative to gamefiles)', 'type' => 'filename', 'rules' => ['nullable', 'string', 'max:180', 'regex:/^[A-Za-z0-9._\/-]+$/', 'not_regex:/\.\./']],
            'map_ui_file' => ['label' => 'World map UI SWF path (relative to gamefiles)', 'type' => 'filename', 'rules' => ['nullable', 'string', 'max:180', 'regex:/^[A-Za-z0-9._\/-]+$/', 'not_regex:/\.\./']],
        ],
        'limits' => [
            'max_bag_slots' => ['label' => 'Maximum bag slots', 'type' => 'number', 'rules' => 'required|integer|min:1|max:500'],
            'max_bank_slots' => ['label' => 'Maximum bank slots', 'type' => 'number', 'rules' => 'required|integer|min:1|max:1000'],
            'max_house_slots' => ['label' => 'Maximum house slots', 'type' => 'number', 'rules' => 'required|integer|min:1|max:500'],
            'max_friends' => ['label' => 'Maximum friends', 'type' => 'number', 'rules' => 'required|integer|min:1|max:1000'],
            'max_loadout_slots' => ['label' => 'Maximum loadout slots', 'type' => 'number', 'rules' => 'required|integer|min:1|max:100'],
        ],
        'data' => [
            'book_lore_json' => ['label' => 'Book of Lore JSON', 'type' => 'json', 'rules' => 'required|string|json'],
            'travel_map_json' => ['label' => 'Travel map JSON', 'type' => 'json', 'rules' => 'required|string|json'],
        ],
    ];

    public function index()
    {
        $groups = [];

        foreach (self::DEFINITIONS as $group => $definitions) {
            foreach ($definitions as $key => $definition) {
                $value = GameSetting::valueFor($key, $this->fallbackFor($key));

                if ($key === 'is_eu') {
                    $value = filter_var($value, FILTER_VALIDATE_BOOL);
                } elseif ($definition['type'] === 'json') {
                    $decoded = json_decode((string) $value);
                    $value = json_last_error() === JSON_ERROR_NONE
                        ? json_encode($decoded, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES)
                        : '{}';
                }

                $groups[$group][] = [
                    'key' => $key,
                    'label' => $definition['label'],
                    'type' => $definition['type'],
                    'value' => $value,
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
                $value = $settings[$key] ?? null;

                if ($definition['type'] === 'checkbox') {
                    $value = $request->boolean("settings.{$key}") ? 'true' : 'false';
                } else {
                    $value = (string) ($value ?? '');
                }

                GameSetting::query()->updateOrCreate(
                    ['key' => $key],
                    ['value' => $value, 'group_name' => $group]
                );
            }
        }

        return redirect()->route('admin.settings.index')->with('status', 'Game settings saved.');
    }

    private function fallbackFor(string $key): mixed
    {
        return match ($key) {
            'book_lore_json' => '{}',
            'travel_map_json' => '{"maps":[]}',
            default => config("game.{$key}", ''),
        };
    }
}
