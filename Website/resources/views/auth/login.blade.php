@extends('layouts.app')
@section('title', 'Log in')
@section('content')
<section class="auth-wrap">
    <div class="auth-aside"><div class="eyebrow">WELCOME BACK</div><h1>Your journey<br><em>continues.</em></h1><p>Sign in with your Saerune username or email address.</p><div class="auth-aside-mark">S</div></div>
    <div class="auth-card">
        <div class="panel-kicker">PLAYER ACCOUNT</div><h2>Log in</h2><p class="form-intro">Enter your account details to continue.</p>
        @if ($errors->any())<div class="form-errors">@foreach($errors->all() as $error)<p>{{ $error }}</p>@endforeach</div>@endif
        <form method="POST" action="{{ route('login.store') }}" class="form-stack">
            @csrf
            <label>Username or email<input name="login" type="text" value="{{ old('login') }}" autocomplete="username" required autofocus></label>
            <label>Password<input name="password" type="password" autocomplete="current-password" required></label>
            <label class="checkbox-label"><input type="checkbox" name="remember" value="1"> Keep me signed in</label>
            <button class="button button-gold button-large button-full" type="submit">Enter Saerune <span>→</span></button>
        </form>
        <div class="auth-bottom">New to Saerune? <a href="{{ route('register') }}">Create an account</a></div>
    </div>
</section>
@endsection
