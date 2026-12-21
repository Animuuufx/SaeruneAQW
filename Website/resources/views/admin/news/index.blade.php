@extends('layouts.app')
@section('title', 'Manage news')
@section('content')
<section class="page-heading compact-heading"><div class="eyebrow">STAFF CONTENT</div><h1>Manage <em>news.</em></h1><p>Create and publish announcements.</p></section>
<div class="admin-toolbar"><span>{{ $posts->total() }} posts</span><a class="button button-gold" href="{{ route('admin.news.create') }}">New post +</a></div>
<div class="admin-table">
    @forelse ($posts as $post)
        <div class="admin-table-row"><div><strong>{{ $post->title }}</strong><small>{{ $post->slug }}</small></div><span class="publish-state {{ $post->is_published ? 'published' : '' }}">{{ $post->is_published ? 'Published' : 'Draft' }}</span><a class="text-link" href="{{ route('admin.news.edit', $post) }}">Edit</a><form method="POST" action="{{ route('admin.news.destroy', $post) }}" onsubmit="return confirm('Delete this post?')">@csrf @method('DELETE')<button class="text-button danger-text" type="submit">Delete</button></form></div>
    @empty<div class="empty-state"><span class="empty-star">✦</span><div><strong>No posts yet.</strong><p>Create the first public update.</p></div></div>@endforelse
</div>
<div class="pagination-wrap">{{ $posts->links() }}</div>
@endsection
