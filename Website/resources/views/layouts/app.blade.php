<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <title>@yield('title', 'Home') · Saerune</title>
    <meta name="description" content="@yield('description', 'Enter the world of Saerune.')">
    <link rel="stylesheet" href="{{ asset('css/site.css') }}">
</head>
<body>
<div class="site-shell">
    <header class="site-header">
        <a class="brand" href="{{ route('home') }}"><span class="brand-mark">S</span><span class="brand-word">SAERUNE<small>ADVENTURE AWAITS</small></span></a>
        <nav class="main-nav" aria-label="Main navigation">
            <a href="{{ route('home') }}" class="{{ request()->routeIs('home') ? 'active' : '' }}">Home</a>
            <a href="{{ route('news.index') }}" class="{{ request()->routeIs('news.*') ? 'active' : '' }}">News</a>
            <a href="{{ route('wiki') }}" class="{{ request()->routeIs('wiki') ? 'active' : '' }}">Wiki</a>
            <a href="{{ route('play') }}" class="{{ request()->routeIs('play') ? 'active' : '' }}">Play</a>
            @auth
                @if (auth()->user()->isStaff())
                    <a href="{{ route('admin.dashboard') }}" class="{{ request()->routeIs('admin.*') ? 'active' : '' }}">Staff</a>
                @endif
            @endauth
        </nav>
        <div class="header-actions">
            @auth
                <a class="button button-quiet" href="{{ route('account.dashboard') }}">Account</a>
                <form method="POST" action="{{ route('logout') }}">@csrf<button class="button button-outline" type="submit">Sign out</button></form>
            @else
                <a class="button button-quiet" href="{{ route('login') }}">Log in</a>
                <a class="button button-gold" href="{{ route('register') }}">Create account</a>
            @endauth
        </div>
    </header>
    @if (session('status'))<div class="flash-message">{{ session('status') }}</div>@endif
    <main>@yield('content')</main>
    <footer class="site-footer">
        <div class="footer-brand">SAERUNE <span>·</span> A WORLD IN PROGRESS</div>
        <div class="footer-copy">An independent fantasy adventure project. All game services are under active development.</div>
    </footer>
</div>
</body>
</html>
