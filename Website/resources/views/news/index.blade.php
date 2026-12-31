@extends('layouts.app')
@section('title', 'News')
@section('content')
<section class="page-heading"><div class="eyebrow">FIELD REPORTS</div><h1>News & <em>updates</em></h1><p>Development notes and announcements from the world of Saerune.</p></section>
<div class="news-list">
    @forelse ($posts as $post)
        <article class="news-row {{ $post->featured_image_url ? 'has-image' : '' }}">
            @if ($post->featured_image_url)
                <a class="news-row-image" href="{{ route('news.show', $post) }}">
                    <img src="{{ $post->featured_image_url }}" alt="{{ $post->title }}" width="545" height="307" loading="lazy">
                </a>
            @endif
            <div class="news-row-body">
                <div class="news-date">{{ $post->published_at?->format('M d, Y') ?? $post->created_at->format('M d, Y') }}</div>
                <h2><a href="{{ route('news.show', $post) }}">{{ $post->title }}</a></h2>
                <p>{{ $post->excerpt ?: \Illuminate\Support\Str::limit(strip_tags($post->body), 180) }}</p>
            </div>
            <a class="news-arrow" href="{{ route('news.show', $post) }}" aria-label="Read {{ $post->title }}">→</a>
        </article>
    @empty<div class="empty-state"><span class="empty-star">✦</span><div><strong>No announcements yet.</strong><p>Check back when the first update is ready.</p></div></div>@endforelse
</div>
<div class="pagination-wrap">{{ $posts->links() }}</div>
@endsection
