@extends('layouts.app')
@section('title', 'My account')
@section('content')
<section class="page-heading"><div class="eyebrow">PLAYER ACCOUNT</div><h1>Welcome, <em>{{ auth()->user()->username }}</em></h1><p>Your Saerune account and adventure details.</p></section>
<div class="account-grid">
    <article class="content-panel"><div class="panel-kicker">ACCOUNT DETAILS</div><dl class="detail-list">
        <div><dt>Username</dt><dd>{{ auth()->user()->username }}</dd></div>
        <div><dt>Email</dt><dd>{{ auth()->user()->email }}</dd></div>
        <div><dt>Account created</dt><dd>{{ auth()->user()->created_at->format('M d, Y') }}</dd></div>
        <div><dt>Access level</dt><dd>{{ auth()->user()->staff_title ?? 'Player' }} ({{ auth()->user()->access_level }})</dd></div>
    </dl></article>
    <article class="content-panel"><div class="panel-kicker">CHARACTERS</div>
        @forelse (auth()->user()->characters as $character)<div class="character-row"><strong>{{ $character->character_name }}</strong><span>Level {{ $character->level }} · {{ $character->class_name }}</span></div>
        @empty<p class="muted-paragraph">No characters are attached to this account yet. Character creation will be connected to the game server in the next backend phase.</p>@endforelse
        <a class="text-link" href="{{ route('play') }}">Game access information →</a>
    </article>
</div>
@if (auth()->user()->isStaff())<div class="staff-shortcut"><span>Staff access detected.</span><a class="text-link" href="{{ route('admin.dashboard') }}">Open staff dashboard →</a></div>@endif
@endsection
