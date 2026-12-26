<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class CharacterApiController extends Controller
{
    public function handle(Request $request, string $operation): JsonResponse
    {
        $plainToken = (string) $request->header('token', '');
        $userId = (int) $request->header('ccid', 0);

        if ($plainToken === '' || $userId < 1) {
            return response()->json(['error' => 'unauthorized'], 401);
        }

        // In this AQW schema, the player account row is also the character.
        // The SmartFox token is the same bcrypt hash stored in users.Hash.
        $user = User::query()
            ->whereKey($userId)
            ->where('Hash', $plainToken)
            ->where('ActivationFlag', '>', 0)
            ->first();

        if (!$user) {
            return response()->json(['error' => 'unauthorized'], 401);
        }

        return match ($operation) {
            'bank' => response()->json([]),
            default => response()->json(['error' => 'unsupported_operation', 'operation' => $operation], 501),
        };
    }
}
