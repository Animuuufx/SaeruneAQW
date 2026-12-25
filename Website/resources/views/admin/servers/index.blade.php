@extends('layouts.app')
@section('title', 'Manage realms')
@section('content')
<section class="page-heading compact-heading">
    <div class="eyebrow">REALM CONFIGURATION</div>
    <h1>Manage <em>realms.</em></h1>
    <p>Control which TCP game realms are offered by the login API.</p>
</section>
<div class="admin-toolbar"><span>{{ $servers->total() }} configured realms</span><a class="button button-gold" href="{{ route('admin.servers.create') }}">Add realm +</a></div>
<div class="admin-table">
    <div class="admin-table-head server-table-head"><span>REALM</span><span>ENDPOINT</span><span>API</span><span>DISPLAY STATUS</span><span></span></div>
    @forelse ($servers as $server)
        <div class="admin-table-row server-table-row">
            <div><strong>{{ $server->name }}</strong><small>Order {{ $server->display_order }}</small></div>
            <span class="level-label">{{ $server->host }}:{{ $server->port }}</span>
            <span class="publish-state {{ $server->is_enabled ? 'published' : '' }}">{{ $server->is_enabled ? 'Enabled' : 'Disabled' }}</span>
            <span class="level-label">{{ $server->is_enabled && $server->is_online ? 'Reported online' : 'Offline' }}</span>
            <div class="server-actions">
                <a class="text-link" href="{{ route('admin.servers.edit', $server) }}">Edit</a>
                <form method="POST" action="{{ route('admin.servers.destroy', $server) }}" onsubmit="return confirm('Permanently delete this realm configuration?')">@csrf @method('DELETE')<button class="text-button danger-text" type="submit">Delete</button></form>
            </div>
        </div>
    @empty
        <div class="empty-state"><span class="empty-star">✦</span><div><strong>No realms configured.</strong><p>Add a game realm to make it available to the login API.</p></div></div>
    @endforelse
</div>
<div class="pagination-wrap">{{ $servers->links() }}</div>
<p class="field-note">“Reported online” is currently a staff-maintained display flag, not a live TCP health check. The runtime heartbeat will replace this once the game server is implemented.</p>
@endsection
