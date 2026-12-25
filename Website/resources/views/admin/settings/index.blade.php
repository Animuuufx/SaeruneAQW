@extends('layouts.app')
@section('title', 'Game settings')
@section('content')
<section class="page-heading compact-heading">
    <div class="eyebrow">REALM CONFIGURATION</div>
    <h1>Game <em>settings.</em></h1>
    <p>Configure the client metadata, client limits, and JSON data returned by the HTTP API.</p>
</section>
<div class="content-panel settings-panel">
    @if ($errors->any())<div class="form-errors">@foreach($errors->all() as $error)<p>{{ $error }}</p>@endforeach</div>@endif
    <form method="POST" action="{{ route('admin.settings.update') }}" class="form-stack">
        @csrf
        @method('PUT')
        @foreach ($groups as $group => $fields)
            <section class="settings-section">
                <div class="settings-section-heading">
                    <div class="panel-kicker">{{ strtoupper($group) }}</div>
                    @if ($group === 'client')<p>These values are returned to the Flash loader and game client.</p>
                    @elseif ($group === 'limits')<p>Slot limits and social limits passed to the client during login.</p>
                    @else<p>Valid JSON is returned directly from the Book of Lore and travel-map API endpoints.</p>@endif
                </div>
                @foreach ($fields as $field)
                    <label class="setting-field">
                        <span>{{ $field['label'] }}</span>
                        @if ($field['type'] === 'checkbox')
                            <span class="checkbox-setting"><input type="checkbox" name="settings[{{ $field['key'] }}]" value="1" @checked(old('settings.'.$field['key'], $field['value']))> Enable this client mode</span>
                        @elseif ($field['type'] === 'json')
                            <textarea name="settings[{{ $field['key'] }}]" rows="10" spellcheck="false">{{ old('settings.'.$field['key'], $field['value']) }}</textarea>
                        @else
                            <input type="{{ $field['type'] === 'number' ? 'number' : 'text' }}" name="settings[{{ $field['key'] }}]" value="{{ old('settings.'.$field['key'], $field['value']) }}" @if($field['type']==='number') min="1" @endif>
                        @endif
                        @error('settings.'.$field['key'])<small class="field-error">{{ $message }}</small>@enderror
                    </label>
                @endforeach
            </section>
        @endforeach
        <div class="form-actions"><button class="button button-gold" type="submit">Save game settings</button></div>
    </form>
</div>
@endsection
