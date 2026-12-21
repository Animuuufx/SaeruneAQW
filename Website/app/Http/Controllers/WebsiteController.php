<?php

namespace App\Http\Controllers;

use App\Models\GameServer;
use App\Models\NewsPost;
use App\Models\User;

class WebsiteController extends Controller
{
    public function home()
    {
        $news = NewsPost::query()
            ->where('is_published', true)
            ->where(fn ($query) => $query->whereNull('published_at')->orWhere('published_at', '<=', now()))
            ->latest('published_at')
            ->latest('created_at')
            ->limit(3)
            ->get();

        $servers = GameServer::query()->orderBy('display_order')->get();
        $onlineCount = $servers->where('is_enabled', true)->where('is_online', true)->count();

        return view('home', compact('news', 'servers', 'onlineCount'));
    }

    public function news()
    {
        $posts = NewsPost::query()
            ->where('is_published', true)
            ->where(fn ($query) => $query->whereNull('published_at')->orWhere('published_at', '<=', now()))
            ->latest('published_at')
            ->latest('created_at')
            ->paginate(8);

        return view('news.index', compact('posts'));
    }

    public function showNews(NewsPost $post)
    {
        abort_unless($post->is_published && (!$post->published_at || $post->published_at->isPast()), 404);

        return view('news.show', compact('post'));
    }

    public function dashboard()
    {
        return view('account.dashboard');
    }

    public function play()
    {
        return view('pages.play');
    }

    public function wiki()
    {
        return view('pages.wiki');
    }

    public function admin()
    {
        $stats = [
            'users' => User::count(),
            'news' => NewsPost::count(),
            'servers' => GameServer::count(),
        ];

        return view('admin.dashboard', compact('stats'));
    }
}
