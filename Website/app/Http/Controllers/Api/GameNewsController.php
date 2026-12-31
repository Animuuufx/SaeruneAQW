<?php

namespace App\\Http\\Controllers\\Api;

use App\\Http\\Controllers\\Controller;
use App\\Models\\NewsPost;
use Illuminate\\Http\\JsonResponse;

class GameNewsController extends Controller
{
    /**
     * Return the game menu/news payload in the format expected by the Flash client.
     *
     * The optional legacy "id" query parameter is intentionally ignored. AQW
     * uses it as a client-side content/version value; it is not a post ID.
     */
    public function __invoke(): JsonResponse
    {
        $news = NewsPost::query()
            ->where('is_published', true)
            ->where(function ($query): void {
                $query->whereNull('published_at')
                    ->orWhere('published_at', '<=', now());
            })
            ->orderByRaw('COALESCE(published_at, created_at) DESC')
            ->orderByDesc('id')
            ->limit(16)
            ->get()
            ->map(function (NewsPost $post): array {
                return [
                    'label' => $post->title,
                    'img' => (string) ($post->featured_image ?? ''),
                    'button1' => [
                        'label' => 'More Details',
                        'strAction' => 'NavigateURL',
                        'strString' => route('news.show', ['post' => $post->slug]),
                    ],
                ];
            })
            ->values()
            ->all();

        return response()->json([
            'News' => $news,
            'Upholder' => [
                'enabled' => (bool) config('gamenews.upholder.enabled', false),
                'img' => (string) config('gamenews.upholder.img', ''),
            ],
            'Game Menu' => config('gamenews.game_menu', []),
            'Shops' => config('gamenews.shops', []),
            'Enhancements' => config('gamenews.enhancements', []),
            'PvP' => config('gamenews.pvp', []),
            'Adventures' => config('gamenews.adventures', []),
        ]);
    }
}
