@extends('layouts.app')
@section('title', 'Staff dashboard')
@section('content')
<section class="page-heading"><div class="eyebrow">STAFF AREA · {{ auth()->user()->staff_title }}</div><h1>Realm <em>management.</em></h1><p>Staff tools for the Saerune website.</p></section>
<div class="stats-grid"><div class="stat-card"><span>REGISTERED ACCOUNTS</span><strong>{{ number_format($stats['users']) }}</strong></div><div class="stat-card"><span>NEWS POSTS</span><strong>{{ number_format($stats['news']) }}</strong></div><div class="stat-card"><span>CONFIGURED REALMS</span><strong>{{ number_format($stats['servers']) }}</strong></div></div>
@if (auth()->user()->canManageNews())
<div class="content-panel admin-links"><div><div class="panel-kicker">CONTENT</div><h2>News management</h2><p class="muted-paragraph">Publish development updates and announcements on the public site.</p></div><a class="button button-gold" href="{{ route('admin.news.index') }}">Manage news →</a></div>
@else
<div class="content-panel"><div class="panel-kicker">MODERATOR ACCESS</div><p class="muted-paragraph">You can view this staff overview. News publishing requires administrator access.</p></div>
@endif
@endsection
