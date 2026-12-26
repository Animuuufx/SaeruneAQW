<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\GameServer;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class GameServerController extends Controller
{
    public function index()
    {
        $servers = GameServer::query()->orderBy('id')->paginate(20);

        return view('admin.servers.index', compact('servers'));
    }

    public function create()
    {
        $server = new GameServer([
            'port' => 5588,
            'is_enabled' => false,
            'is_online' => false,
        ]);

        return view('admin.servers.form', compact('server'));
    }

    public function store(Request $request)
    {
        $data = $this->validatedData($request);
        $data['is_enabled'] = $request->boolean('is_enabled');
        $data['is_online'] = $data['is_enabled'] && $request->boolean('is_online');

        GameServer::create($data);

        return redirect()->route('admin.servers.index')->with('status', 'Realm created.');
    }

    public function edit(GameServer $server)
    {
        return view('admin.servers.form', compact('server'));
    }

    public function update(Request $request, GameServer $server)
    {
        $data = $this->validatedData($request, $server);
        $data['is_enabled'] = $request->boolean('is_enabled');
        $data['is_online'] = $data['is_enabled'] && $request->boolean('is_online');

        $server->update($data);

        return redirect()->route('admin.servers.index')->with('status', 'Realm settings updated.');
    }

    public function destroy(GameServer $server)
    {
        $server->delete();

        return redirect()->route('admin.servers.index')->with('status', 'Realm deleted.');
    }

    private function validatedData(Request $request, ?GameServer $server = null): array
    {
        return $request->validate([
            'name' => [
                'required', 'string', 'max:64',
                Rule::unique('servers', 'Name')->ignore($server?->id),
            ],
            'host' => ['required', 'string', 'max:18', 'regex:/^[A-Za-z0-9.:-]+$/'],
            'port' => ['required', 'integer', 'min:1', 'max:65535'],
            'maintenance_message' => ['nullable', 'string', 'max:60000'],
            'display_order' => ['nullable', 'integer', 'min:0', 'max:65535'],
            'is_enabled' => ['nullable', 'boolean'],
            'is_online' => ['nullable', 'boolean'],
        ]);
    }
}
