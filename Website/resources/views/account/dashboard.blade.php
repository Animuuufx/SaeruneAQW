@extends('layouts.app')
@section('title', 'My account')
@section('content')
<section class="page-heading"><div class="eyebrow">PLAYER ACCOUNT</div><h1>Welcome, <em>{{ auth()->user()->username }}</em></h1><p>Your Saerune account and adventure details.</p></section>
<div class="account-grid">
    <article class="content-panel"><div class="panel-kicker">ACCOUNT DETAILS</div><dl class="detail-list">
        <div><dt>Username</dt><dd>{{ auth()->user()->username }}</dd></div>
        <div><dt>Email</dt><dd>{{ auth()->user()->email }}</dd></div>
        <div><dt>Account created</dt><dd>{{ auth()->user()->created_at?->format('M d, Y') ?? 'Unknown' }}</dd></div>
        <div><dt>Last login</dt><dd>{{ auth()->user()->last_login_at?->format('M d, Y H:i') ?? 'Not recorded' }}</dd></div>
        <div><dt>Access level</dt><dd>{{ auth()->user()->staff_title ?? 'Player' }} ({{ auth()->user()->access_level }})</dd></div>
    </dl></article>
    <article class="content-panel"><div class="panel-kicker">CHARACTER</div>
        <div class="character-row"><strong>{{ auth()->user()->username }}</strong><span>Level {{ auth()->user()->level }} · {{ auth()->user()->gender ?? 'M' }}</span></div>
        <div class="detail-list">
            <div><dt>Gold</dt><dd>{{ number_format(auth()->user()->gold) }}</dd></div>
            <div><dt>Coins</dt><dd>{{ number_format(auth()->user()->coins) }}</dd></div>
        </div>
        <p class="muted-paragraph">The game stores player and character data in the same users record.</p>
        <a class="text-link" href="{{ route('play') }}">Game access information →</a>
    </article>
</div>
@if (auth()->user()->isStaff())<div class="staff-shortcut"><span>Staff access detected.</span><a class="text-link" href="{{ route('admin.dashboard') }}">Open staff dashboard →</a></div>@endif
@endsection
