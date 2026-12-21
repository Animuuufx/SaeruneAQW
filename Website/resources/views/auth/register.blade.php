@extends('layouts.app')
@section('title', 'Create account')
@section('content')
<section class="auth-wrap">
    <div class="auth-aside"><div class="eyebrow">YOUR ADVENTURE STARTS HERE</div><h1>Make a name<br><em>for yourself.</em></h1><p>Create your Saerune account. Character creation and game access will be connected as the realm backend is brought online.</p><div class="auth-aside-mark">S</div></div>
    <div class="auth-card">
        <div class="panel-kicker">PLAYER ACCOUNT</div><h2>Create account</h2><p class="form-intro">Choose your account details.</p>
        @if ($errors->any())<div class="form-errors">@foreach($errors->all() as $error)<p>{{ $error }}</p>@endforeach</div>@endif
        <form method="POST" action="{{ route('register.store') }}" class="form-stack">
            @csrf
            <label>Username<input name="username" type="text" value="{{ old('username') }}" minlength="3" maxlength="20" autocomplete="username" required></label>
            <label>Email address<input name="email" type="email" value="{{ old('email') }}" autocomplete="email" required></label>
            <label>Password<input name="password" type="password" minlength="10" autocomplete="new-password" required></label>
            <label>Confirm password<input name="password_confirmation" type="password" minlength="10" autocomplete="new-password" required></label>
            <button class="button button-gold button-large button-full" type="submit">Create my account <span>→</span></button>
        </form>
        <div class="auth-bottom">Already have an account? <a href="{{ route('login') }}">Log in</a></div>
    </div>
</section>
@endsection
