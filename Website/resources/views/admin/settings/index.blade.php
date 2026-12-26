@extends('layouts.app')
@section('title', 'Game settings')
@section('content')
<section class="page-heading compact-heading">
    <div class="eyebrow">REALM CONFIGURATION</div>
    <h1>Game <em>settings.</em></h1>
    <p>These values are read from and saved directly to the emulator's settings_login table.</p>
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
                    @if ($group === 'loader')<p>Values returned to the game loader from the legacy loader settings.</p>
                    @else<p>Client assets and limits returned to the game client from the legacy game settings.</p>@endif
                </div>
                @foreach ($fields as $field)
                    <label class="setting-field">
                        <span>{{ $field['label'] }}</span>
                        <input type="{{ $field['type'] === 'number' ? 'number' : 'text' }}" name="settings[{{ $field['key'] }}]" value="{{ old('settings.'.$field['key'], $field['value']) }}" @if($field['type']==='number') min="1" @endif>
                        @error('settings.'.$field['key'])<small class="field-error">{{ $message }}</small>@enderror
                    </label>
                @endforeach
            </section>
        @endforeach
        <div class="form-actions"><button class="button button-gold" type="submit">Save game settings</button></div>
    </form>
</div>
@endsection
