@extends('layouts.app')
@section('title', $post->exists ? 'Edit news' : 'New news post')
@section('content')
<section class="page-heading compact-heading"><div class="eyebrow">STAFF CONTENT</div><h1>{{ $post->exists ? 'Edit' : 'Create' }} <em>news.</em></h1></section>
<div class="content-panel editor-panel">
    @if ($errors->any())<div class="form-errors">@foreach($errors->all() as $error)<p>{{ $error }}</p>@endforeach</div>@endif
    <form method="POST" action="{{ $post->exists ? route('admin.news.update', $post) : route('admin.news.store') }}" class="form-stack">
        @csrf @if ($post->exists) @method('PUT') @endif
        <label>Title<input name="title" value="{{ old('title', $post->title) }}" required maxlength="180"></label>
        <label>URL slug<input name="slug" value="{{ old('slug', $post->slug) }}" placeholder="Generated from title when blank"></label>
        <label>Short summary<input name="excerpt" value="{{ old('excerpt', $post->excerpt) }}" maxlength="320"></label>
        <label>Featured image filename<input name="featured_image" value="{{ old('featured_image', $post->featured_image) }}" maxlength="255" placeholder="e.g. saerune-welcome.jpg"></label>
        <p class="form-hint">Place the image in public/gamefiles/gameMenu/images/ and enter only its filename. It will appear on the website news post and in the GameMenu news feed.</p>
        <label>Article body<textarea name="body" rows="12" required>{{ old('body', $post->body) }}</textarea></label>
        <label>Publish date<input name="published_at" type="datetime-local" value="{{ old('published_at', $post->published_at?->format('Y-m-d\TH:i')) }}"></label>
        <label class="checkbox-label"><input type="checkbox" name="is_published" value="1" @checked(old('is_published', $post->is_published))> Publish this post</label>
        <div class="form-actions"><button class="button button-gold" type="submit">Save post</button><a class="text-link" href="{{ route('admin.news.index') }}">Cancel</a></div>
    </form>
</div>
@endsection
