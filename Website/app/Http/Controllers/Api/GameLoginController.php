<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\GameServer;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class GameLoginController extends Controller
{
    public function __invoke(Request $request): JsonResponse
    {
        $identifier = trim((string) $request->input('user', ''));
        $password = (string) $request->input('pass', '');

        $user = $identifier === '' ? null : User::query()
            ->where(fn ($query) => $query->where('Name', $identifier)->orWhere('Email', $identifier))
            ->first();

        if (!$user || !$user->is_active || $password === '' || !Hash::check($password, $user->getAuthPassword())) {
            return response()->json([
                'login' => ['bSuccess' => 0, 'sMsg' => 'The username or password was not accepted.'],
                'servers' => [],
                'polldata' => [],
            ]);
        }

        $user->LastLogin = now()->format('Y-m-d H:i:s');
        $user->save();

        // SmartFox login passes this value as the emulator password. The Java
        // extension validates it against users.Hash, so it must remain identical.
        $servers = GameServer::query()
            ->where('Status', '>=', 2)
            ->orderBy('id')
            ->get()
            ->map(fn (GameServer $server) => [
                'sName' => $server->Name,
                'sIP' => $server->IP,
                'iPort' => (int) $server->Port,
                'bOnline' => (int) $server->Online,
                'bUpg' => (int) $server->Upgrade,
                'iChat' => (int) $server->Chat,
                'iCount' => (int) $server->Count,
                'iLevel' => (int) $server->Level,
                'iMax' => (int) $server->Max,
                'sLang' => 'en',
                'sMOTD' => (string) $server->MOTD,
            ])
            ->values();

        return response()->json([
            'login' => [
                'bSuccess' => 1,
                'sMsg' => '',
                'unm' => strtolower($user->Name),
                'sToken' => $user->getAuthPassword(),
                'iAccess' => (int) $user->Access,
                // The Flash ServerList filters each server against the
                // player's level before it creates the clickable server row.
                'iLevel' => (int) $user->Level,
                'iAge' => (int) $user->Age,
                'iUpgDays' => (int) $user->UpgradeDays,
                // Saerune currently has no Moglin-Sage-only restriction or
                // email-verification gate in the website account flow.
                'bCCOnly' => 0,
                'iEmailStatus' => 3,
                'userid' => (int) $user->id,
            ],
            'servers' => $servers,
            'polldata' => [],
        ]);
    }
}
