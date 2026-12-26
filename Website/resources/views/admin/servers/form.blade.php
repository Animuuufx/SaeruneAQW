@extends('layouts.app')
@section('title', $server->exists ? 'Edit realm' : 'Add realm')
@section('content')
<section class="page-heading compact-heading">
    <div class="eyebrow">REALM CONFIGURATION</div>
    <h1>{{ $server->exists ? 'Edit' : 'Add' }} <em>realm.</em></h1>
    <p>Enter the TCP host and port that the Flash client will connect to after login.</p>
</section>
<div class="content-panel editor-panel">
    @if ($errors->any())<div class="form-errors">@foreach($errors->all() as $error)<p>{{ $error }}</p>@endforeach</div>@endif
    <form method="POST" action="{{ $server->exists ? route('admin.servers.update', $server) : route('admin.servers.store') }}" class="form-stack">
        @csrf
        @if ($server->exists) @method('PUT') @endif
        <label>Realm name<input name="name" value="{{ old('name', $server->name) }}" required maxlength="64"></label>
        <div class="form-two-column">
            <label>Host / IP address<input name="host" value="{{ old('host', $server->host) }}" required maxlength="18" placeholder="127.0.0.1"></label>
            <label>TCP port<input name="port" type="number" min="1" max="65535" value="{{ old('port', $server->port ?: 5588) }}" required></label>
        </div>
        <label>Message of the day<input name="maintenance_message" value="{{ old('maintenance_message', $server->maintenance_message) }}" maxlength="255" placeholder="Welcome to Saerune."></label>
        @if ($server->exists)
            <div class="read-only-line"><span>Server list position</span><strong>#{{ $server->id }}</strong></div>
        @endif
        <label>Login API availability
            <select name="is_enabled" required>
                <option value="1" @selected((string) old('is_enabled', $server->is_enabled ? '1' : '0') === '1')>Enabled — include in game login server list</option>
                <option value="0" @selected((string) old('is_enabled', $server->is_enabled ? '1' : '0') === '0')>Disabled — do not show to players</option>
            </select>
        </label>
        <label>Website status display
            <select name="is_online" required>
                <option value="1" @selected((string) old('is_online', $server->is_online ? '1' : '0') === '1')>Reported online</option>
                <option value="0" @selected((string) old('is_online', $server->is_online ? '1' : '0') === '0')>Offline / maintenance</option>
            </select>
        </label>
        <p class="field-note">The legacy servers table orders realms by ID. Online status is maintained by the emulator while it runs. Enabling a realm exposes its host and port to the client, so only enable it when the TCP server is listening there.</p>
        <div class="form-actions"><button class="button button-gold" type="submit">Save realm</button><a class="text-link" href="{{ route('admin.servers.index') }}">Cancel</a></div>
    </form>
</div>
@endsection
