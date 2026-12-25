@extends('layouts.app')
@section('title', 'Staff dashboard')
@section('content')
<section class="page-heading">
    <div class="eyebrow">STAFF AREA · {{ auth()->user()->staff_title }}</div>
    <h1>Realm <em>management.</em></h1>
    <p>Website administration and game configuration for Saerune.</p>
</section>

<div class="stats-grid">
    <div class="stat-card"><span>REGISTERED ACCOUNTS</span><strong>{{ number_format($stats['users']) }}</strong></div>
    <div class="stat-card"><span>NEWS POSTS</span><strong>{{ number_format($stats['news']) }}</strong></div>
    <div class="stat-card"><span>CONFIGURED REALMS</span><strong>{{ number_format($stats['servers']) }}</strong></div>
</div>

@if (auth()->user()->access_level >= 60)
    <div class="admin-module-grid">
        <a class="admin-module-card" href="{{ route('admin.players.index') }}">
            <span class="admin-module-icon">♙</span><span class="panel-kicker">ACCOUNTS</span>
            <strong>Player management</strong><small>Search accounts, suspend access, and reset passwords.</small>
            <b>Manage players →</b>
        </a>
        <a class="admin-module-card" href="{{ route('admin.settings.index') }}">
            <span class="admin-module-icon">⚙</span><span class="panel-kicker">CLIENT CONFIG</span>
            <strong>Game settings</strong><small>Update loader metadata, client limits, and API JSON data.</small>
            <b>Configure game →</b>
        </a>
        <a class="admin-module-card" href="{{ route('admin.servers.index') }}">
            <span class="admin-module-icon">⌁</span><span class="panel-kicker">REALMS</span>
            <strong>Realm management</strong><small>Configure TCP hosts, ports, availability, and status labels.</small>
            <b>Manage realms →</b>
        </a>
        <a class="admin-module-card" href="{{ route('admin.news.index') }}">
            <span class="admin-module-icon">✎</span><span class="panel-kicker">CONTENT</span>
            <strong>News management</strong><small>Create, edit, publish, and remove website announcements.</small>
            <b>Manage news →</b>
        </a>
    </div>
@else
    <div class="content-panel">
        <div class="panel-kicker">MODERATOR ACCESS</div>
        <p class="muted-paragraph">You can view this staff overview. Player, realm, and game settings management require administrator access.</p>
    </div>
@endif
@endsection
