@extends('layouts.app')
@section('title', 'Edit player')
@section('content')
<section class="page-heading compact-heading">
    <div class="eyebrow">ACCOUNT #{{ $player->id }}</div>
    <h1>Edit <em>{{ $player->username }}.</em></h1>
    <p>Manage account details, access, and login security.</p>
</section>
<div class="content-panel editor-panel">
    @if ($errors->any())<div class="form-errors">@foreach($errors->all() as $error)<p>{{ $error }}</p>@endforeach</div>@endif
    <form method="POST" action="{{ route('admin.players.update', $player) }}" class="form-stack">
        @csrf
        @method('PUT')
        <label>Username<input name="username" value="{{ old('username', $player->username) }}" required minlength="3" maxlength="32"></label>
        <label>Email address<input name="email" type="email" value="{{ old('email', $player->email) }}" required maxlength="64"></label>
        <label>Account status
            <select name="is_active" required>
                <option value="1" @selected((string) old('is_active', $player->is_active ? '1' : '0') === '1')>Active — can sign in</option>
                <option value="0" @selected((string) old('is_active', $player->is_active ? '1' : '0') === '0')>Suspended — sign-in blocked</option>
            </select>
        </label>
        @if (auth()->user()->access_level >= 100 && $player->id !== auth()->id())
            <label>Staff access level
                <select name="access_level">
                    <option value="0" @selected((int) old('access_level', $player->access_level) === 0)>0 — Player</option>
                    <option value="40" @selected((int) old('access_level', $player->access_level) === 40)>40 — Moderator</option>
                    <option value="60" @selected((int) old('access_level', $player->access_level) === 60)>60 — Administrator</option>
                    <option value="100" @selected((int) old('access_level', $player->access_level) === 100)>100 — Owner</option>
                </select>
            </label>
            <p class="field-note">Only owners can change staff access. At least one active owner account must remain.</p>
        @else
            <div class="read-only-line"><span>Access level</span><strong>{{ $player->staff_title ?? 'Player' }} · {{ $player->access_level }}</strong></div>
        @endif
        <div class="form-divider"></div>
        <div class="panel-kicker">OPTIONAL PASSWORD RESET</div>
        <p class="field-note">Leave both password fields empty to keep the current password. Changing it replaces the hash used for future game logins.</p>
        <label>New password<input name="password" type="password" minlength="10" autocomplete="new-password"></label>
        <label>Confirm new password<input name="password_confirmation" type="password" minlength="10" autocomplete="new-password"></label>
        <div class="read-only-line"><span>Last login</span><strong>{{ $player->last_login_at?->format('M d, Y H:i') ?? 'Never' }}</strong></div>
        <div class="read-only-line"><span>Registered</span><strong>{{ $player->created_at?->format('M d, Y H:i') ?? 'Unknown' }}</strong></div>
        <div class="form-actions"><button class="button button-gold" type="submit">Save account</button><a class="text-link" href="{{ route('admin.players.index') }}">Back to players</a></div>
    </form>
</div>
@endsection
