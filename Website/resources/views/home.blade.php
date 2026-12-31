@extends('layouts.app')
@section('title', 'Home')
@section('content')
<section class="hero">
    <div class="hero-copy">
        <div class="eyebrow"><span class="eyebrow-line"></span> A NEW ADVENTURE BEGINS</div>
        <h1>Find your place<br><em>in the legend.</em></h1>
        <p class="hero-lead">Saerune is a new fantasy world built around exploration, battles, and the people you meet along the way.</p>
        <div class="hero-actions">
            <a class="button button-gold button-large" href="{{ route('register') }}">Begin your journey <span>→</span></a>
            <a class="text-link" href="{{ route('news.index') }}">Read the latest news</a>
        </div>
    </div>
    <div class="hero-art">
        <div class="crest-ring crest-ring-outer"></div><div class="crest-ring crest-ring-inner"></div>
        <div class="crest-sigil">S</div><div class="crest-caption">SAERUNE <span>✦</span> EST. 2026</div>
    </div>
</section>
<section class="status-grid">
    <article class="status-panel">
        <div class="panel-kicker">REALM STATUS</div>
        <div class="status-main"><span class="status-indicator {{ $onlineCount > 0 ? 'is-online' : 'is-offline' }}"></span><div><strong>{{ $onlineCount > 0 ? 'Realm available' : 'Realm offline' }}</strong><small>{{ $onlineCount }} of {{ $servers->count() }} configured realms online</small></div></div>
        <div class="panel-foot">Game services are not live until a realm is configured and started.</div>
    </article>
    <article class="discord-panel">
        <div class="discord-icon">◎</div><div class="discord-copy"><div class="panel-kicker">THE COMMUNITY</div><strong>Meet other adventurers</strong><small>Follow development and get project updates.</small></div>
        @if (config('game.discord_url'))<a class="button button-outline" href="{{ config('game.discord_url') }}" target="_blank" rel="noopener">Join Discord ↗</a>@else<span class="muted-note">Invite coming soon</span>@endif
    </article>
</section>
<section class="section-block">
    <div class="section-heading"><div><div class="eyebrow">FROM THE TEAM</div><h2>Latest news</h2></div><a class="text-link" href="{{ route('news.index') }}">All updates <span>→</span></a></div>
    @if ($news->isNotEmpty())
        <div class="news-grid">
            @foreach ($news as $post)
                <a class="news-card" href="{{ route('news.show', $post) }}">
                    @if ($post->featured_image_url)
                        <div class="news-card-image"><img src="{{ $post->featured_image_url }}" alt="{{ $post->title }}" width="545" height="307" loading="lazy"></div>
                    @endif
                    <div class="news-meta">{{ $post->published_at?->format('M d, Y') ?? $post->created_at->format('M d, Y') }}</div>
                    <h3>{{ $post->title }}</h3>
                    <p>{{ $post->excerpt ?: \Illuminate\Support\Str::limit(strip_tags($post->body), 135) }}</p>
                    <span class="read-more">Read update <b>→</b></span>
                </a>
            @endforeach
        </div>
    @else
        <div class="empty-state"><span class="empty-star">✦</span><div><strong>The story is being written.</strong><p>Development updates will appear here as the world takes shape.</p></div></div>
    @endif
</section>
<section class="intro-band"><div><div class="eyebrow">BUILT FROM THE GROUND UP</div><h2>A fresh world.<br><em>A familiar sense of adventure.</em></h2></div><p>Accounts, characters, realms, and game services are being developed as one connected Saerune platform. The original client sources are protocol references while the backend is built independently.</p></section>
@endsection
