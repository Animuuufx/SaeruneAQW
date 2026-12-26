<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

class PlayerController extends Controller
{
    public function index(Request $request)
    {
        $search = trim((string) $request->query('q', ''));

        $players = User::query()
            ->when($request->user()->access_level < 100, fn ($query) => $query->where('Access', '<', $request->user()->access_level))
            ->when($search !== '', function ($query) use ($search): void {
                $query->where(function ($where) use ($search): void {
                    $where->where('Name', 'like', "%{$search}%")
                        ->orWhere('Email', 'like', "%{$search}%");

                    if (ctype_digit($search)) {
                        $where->orWhere('id', (int) $search);
                    }
                });
            })
            ->orderByDesc('DateCreated')
            ->paginate(20)
            ->withQueryString();

        return view('admin.players.index', compact('players', 'search'));
    }

    public function edit(User $player)
    {
        return view('admin.players.edit', compact('player'));
    }

    public function update(Request $request, User $player)
    {
        $actor = $request->user();

        abort_unless($actor && ($actor->access_level >= 100 || $player->access_level < $actor->access_level), 403);

        if ($request->has('access_level')) {
            abort_unless($actor->access_level >= 100 && $player->id !== $actor->id, 403);
        }

        if ($player->id === $actor->id && $request->has('is_active') && !$request->boolean('is_active')) {
            throw ValidationException::withMessages([
                'is_active' => 'You cannot deactivate your own account.',
            ]);
        }

        $rules = [
            'username' => [
                'required', 'string', 'min:3', 'max:32', 'alpha_dash',
                Rule::unique('users', 'Name')->ignore($player->id),
            ],
            'email' => [
                'required', 'email', 'max:64',
                Rule::unique('users', 'Email')->ignore($player->id),
            ],
            'is_active' => ['required', 'boolean'],
            'password' => ['nullable', 'string', 'min:10', 'confirmed'],
        ];

        if ($actor->access_level >= 100 && $player->id !== $actor->id && $request->has('access_level')) {
            $rules['access_level'] = ['required', 'integer', Rule::in([0, 40, 60, 100])];
        }

        $data = $request->validate($rules);
        $newLevel = array_key_exists('access_level', $data) ? (int) $data['access_level'] : $player->access_level;
        $newActiveState = (bool) $data['is_active'];

        if ($player->access_level >= 100 && ($newLevel < 100 || !$newActiveState)) {
            $otherActiveOwners = User::query()
                ->where('id', '!=', $player->id)
                ->where('Access', '>=', 100)
                ->where('ActivationFlag', '>', 0)
                ->count();

            if ($otherActiveOwners === 0) {
                throw ValidationException::withMessages([
                    'access_level' => 'The last active owner account cannot be demoted or deactivated.',
                ]);
            }
        }

        $passwordChanged = isset($data['password']) && $data['password'] !== '';

        $player->username = $data['username'];
        $player->email = $data['email'];
        $player->is_active = $newActiveState;

        if ($actor->access_level >= 100 && $player->id !== $actor->id && array_key_exists('access_level', $data)) {
            $player->access_level = $newLevel;
        }

        if ($passwordChanged) {
            // The model hashes this value into the legacy users.Hash column.
            $player->password = $data['password'];
        }

        $player->save();

        return redirect()
            ->route('admin.players.edit', $player)
            ->with('status', 'Player account updated.');
    }
}
