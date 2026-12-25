@extends('layouts.app')
@section('title', 'Manage players')
@section('content')
<section class="page-heading compact-heading">
    <div class="eyebrow">ACCOUNT ADMINISTRATION</div>
    <h1>Manage <em>players.</em></h1>
    <p>Find player accounts, review their status, and update account details.</p>
</section>
<div class="admin-toolbar">
    <form method="GET" action="{{ route('admin.players.index') }}" class="admin-search">
        <input name="q" value="{{ $search }}" placeholder="Search username, email, or player ID">
        <button class="button button-outline" type="submit">Search</button>
        @if ($search !== '')<a class="text-link" href="{{ route('admin.players.index') }}">Clear</a>@endif
    </form>
    <span>{{ $players->total() }} accounts</span>
</div>
<div class="admin-table admin-player-table">
    <div class="admin-table-head"><span>PLAYER</span><span>ACCESS</span><span>STATUS</span><span>CHARACTERS</span><span></span></div>
    @forelse ($players as $player)
        <div class="admin-table-row">
            <div><strong>{{ $player->username }}</strong><small>#{{ $player->id }} · {{ $player->email }}</small></div>
            <span class="level-label">{{ $player->staff_title ?? 'Player' }} · {{ $player->access_level }}</span>
            <span class="publish-state {{ $player->is_active ? 'published' : '' }}">{{ $player->is_active ? 'Active' : 'Suspended' }}</span>
            <span class="level-label">{{ $player->characters_count }}</span>
            <a class="text-link" href="{{ route('admin.players.edit', $player) }}">Manage →</a>
        </div>
    @empty
        <div class="empty-state"><span class="empty-star">✦</span><div><strong>No accounts found.</strong><p>Try another username, email address, or account ID.</p></div></div>
    @endforelse
</div>
<div class="pagination-wrap">{{ $players->links() }}</div>
@endsection
