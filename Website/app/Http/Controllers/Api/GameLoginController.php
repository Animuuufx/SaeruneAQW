<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\GameServer;
use App\Models\GameSession;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class GameLoginController extends Controller
{
    public function __invoke(Request $request): JsonResponse
    {
        $identifier = trim((string) $request->input('user', ''));
        $password = (string) $request->input('pass', '');

        $user = $identifier === '' ? null : User::query()
            ->where(fn ($query) => $query->where('username', $identifier)->orWhere('email', $identifier))
            ->first();

        if (!$user || !$user->is_active || $password === '' || !Hash::check($password, $user->password)) {
            return response()->json([
                'login' => ['bSuccess' => 0, 'sMsg' => 'The username or password was not accepted.'],
                'servers' => [],
                'polldata' => [],
            ]);
        }

        $plainToken = Str::random(64);

        GameSession::create([
            'user_id' => $user->id,
            'token_hash' => hash('sha256', $plainToken),
            'expires_at' => now()->addHours(8),
            'last_seen_at' => now(),
            'ip_address' => $request->ip(),
            'user_agent' => substr((string) $request->userAgent(), 0, 1000),
        ]);

        $servers = GameServer::query()
            ->where('is_enabled', true)
            ->orderBy('display_order')
            ->get()
            ->map(fn (GameServer $server) => [
                'sName' => $server->name,
                'sIP' => $server->host,
                'iPort' => $server->port,
            ])
            ->values();

        $user->forceFill(['last_login_at' => now()])->save();

        return response()->json([
            'login' => [
                'bSuccess' => 1,
                'sMsg' => '',
                'unm' => strtolower($user->username),
                'sToken' => $plainToken,
                'iAccess' => (int) $user->access_level,
                'userid' => (int) $user->id,
            ],
            'servers' => $servers,
            'polldata' => [],
        ]);
    }
}
