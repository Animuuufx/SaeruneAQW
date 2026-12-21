<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\NewsPost;
use Illuminate\Http\Request;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class NewsController extends Controller
{
    public function index()
    {
        $posts = NewsPost::query()->with('author')->latest()->paginate(15);

        return view('admin.news.index', compact('posts'));
    }

    public function create()
    {
        $post = new NewsPost();

        return view('admin.news.form', compact('post'));
    }

    public function store(Request $request)
    {
        $data = $this->validatedData($request);
        $data['author_user_id'] = $request->user()->id;
        $data['slug'] = $this->uniqueSlug($data['slug'] ?? $data['title']);
        $data['is_published'] = $request->boolean('is_published');
        $data['published_at'] = $data['is_published'] ? (($data['published_at'] ?? null) ?: now()) : null;

        NewsPost::create($data);

        return redirect()->route('admin.news.index')->with('status', 'News post created.');
    }

    public function edit(NewsPost $post)
    {
        return view('admin.news.form', compact('post'));
    }

    public function update(Request $request, NewsPost $post)
    {
        $data = $this->validatedData($request, $post);
        $data['slug'] = $this->uniqueSlug($data['slug'] ?? $data['title'], $post->id);
        $data['is_published'] = $request->boolean('is_published');
        $data['published_at'] = $data['is_published'] ? (($data['published_at'] ?? null) ?: now()) : null;

        $post->update($data);

        return redirect()->route('admin.news.index')->with('status', 'News post updated.');
    }

    public function destroy(NewsPost $post)
    {
        $post->delete();

        return redirect()->route('admin.news.index')->with('status', 'News post deleted.');
    }

    private function validatedData(Request $request, ?NewsPost $post = null): array
    {
        return $request->validate([
            'title' => ['required', 'string', 'max:180'],
            'slug' => ['nullable', 'string', 'max:190', Rule::unique('news_posts', 'slug')->ignore($post?->id)],
            'excerpt' => ['nullable', 'string', 'max:320'],
            'body' => ['required', 'string'],
            'published_at' => ['nullable', 'date'],
        ]);
    }

    private function uniqueSlug(string $value, ?int $ignoreId = null): string
    {
        $base = Str::slug($value) ?: 'news';
        $slug = $base;
        $suffix = 2;

        while (NewsPost::query()->where('slug', $slug)->when($ignoreId, fn ($q) => $q->where('id', '!=', $ignoreId))->exists()) {
            $slug = $base.'-'.$suffix++;
        }

        return $slug;
    }
}
