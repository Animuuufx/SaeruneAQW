<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Character;
use App\Models\GameSession;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class CharacterApiController extends Controller
{
    public function handle(Request $request, string $operation): JsonResponse
    {
        $plainToken = (string) $request->header('token', '');
        $characterId = (int) $request->header('ccid', 0);

        if ($plainToken === '' || $characterId < 1) {
            return response()->json(['error' => 'unauthorized'], 401);
        }

        $session = GameSession::query()
            ->with('user')
            ->where('token_hash', hash('sha256', $plainToken))
            ->where('expires_at', '>', now())
            ->first();

        if (!$session || !$session->user || !$session->user->is_active) {
            return response()->json(['error' => 'unauthorized'], 401);
        }

        $character = Character::query()
            ->whereKey($characterId)
            ->where('user_id', $session->user_id)
            ->first();

        if (!$character) {
            return response()->json(['error' => 'character_not_found'], 404);
        }

        $session->forceFill(['last_seen_at' => now()])->save();

        return match ($operation) {
            'bank' => response()->json([]),
            default => response()->json(['error' => 'unsupported_operation', 'operation' => $operation], 501),
        };
    }
}
