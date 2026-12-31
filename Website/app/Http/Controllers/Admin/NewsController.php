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
        $data['author_id'] = $request->user()->id;
        $data['slug'] = $this->uniqueSlug($data['slug'] ?? $data['title']);
        $data['is_published'] = $request->boolean('is_published');
        $data['published_at'] = $data['is_published'] ? (($data['published_at'] ?? null) ?: now()) : null;
        $data['content'] = $data['body'];
        unset($data['body']);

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
        $data['content'] = $data['body'];
        unset($data['body']);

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
            'title' => ['required', 'string', 'max:255'],
            'slug' => ['nullable', 'string', 'max:255', Rule::unique('news_posts', 'slug')->ignore($post?->id)],
            'excerpt' => ['nullable', 'string', 'max:60000'],
            'body' => ['required', 'string'],
            'featured_image' => ['nullable', 'string', 'max:2048'],
            'published_at' => ['nullable', 'date'],
        ]);
    }

    private function uniqueSlug(string $value, ?int $ignoreId = null): string
    {
        $base = Str::slug($value) ?: 'news';
        $slug = Str::limit($base, 245, '');
        $slug = rtrim($slug, '-');
        $slug = $slug !== '' ? $slug : 'news';
        $candidate = $slug;
        $suffix = 2;

        while (NewsPost::query()->where('slug', $candidate)->when($ignoreId, fn ($q) => $q->where('id', '!=', $ignoreId))->exists()) {
            $candidate = Str::limit($slug, 245, '').'-'.$suffix++;
        }

        return $candidate;
    }
}
