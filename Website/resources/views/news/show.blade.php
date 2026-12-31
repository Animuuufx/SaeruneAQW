@extends('layouts.app')
@section('title', $post->title)
@section('content')
<article class="article-page">
    <a class="text-link back-link" href="{{ route('news.index') }}">← Back to news</a>
    <div class="eyebrow">SAERUNE DISPATCH</div><h1>{{ $post->title }}</h1>
    <div class="article-meta">{{ $post->published_at?->format('F d, Y') ?? $post->created_at->format('F d, Y') }}@if($post->author) · Posted by {{ $post->author->username }}@endif</div>
    @if ($post->featured_image_url)
        <figure class="article-featured-image">
            <img src="{{ $post->featured_image_url }}" alt="{{ $post->title }}" width="545" height="307" fetchpriority="high">
        </figure>
    @endif
    @if ($post->excerpt)<p class="article-excerpt">{{ $post->excerpt }}</p>@endif
    <div class="article-body">{!! nl2br(e($post->body)) !!}</div>
</article>
@endsection
