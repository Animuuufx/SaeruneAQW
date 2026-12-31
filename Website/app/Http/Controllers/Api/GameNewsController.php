<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\NewsPost;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;

class GameNewsController extends Controller
{
    /**
     * Return the game menu/news payload in the format expected by the Flash client.
     *
     * The GameMenu SWF appends "gameMenu/images/" to each News.img value.
     * Therefore, this API must return the image filename only.
     */
    public function __invoke(): JsonResponse
    {
        // Database flags control which shops and maps appear in the GameMenu.
        $shops = DB::table('shops')
            ->where('gameMenu', 1)
            ->orderBy('id')
            ->get()
            ->map(static fn ($shop): array => [
                'text' => (string) $shop->Name,
                'ico' => 'bag',
                'strAction' => 'Item Shop',
                'intID' => (int) $shop->id,
            ])
            ->values()
            ->all();

        $adventures = DB::table('maps')
            ->where('gameMenu', 1)
            ->orderBy('id')
            ->get()
            ->map(static fn ($map): array => [
                'text' => ucfirst((string) $map->Name),
                'ico' => 'crossedswords',
                'strAction' => '/Join',
                'strString' => strtolower((string) $map->Name),
                'strFrame' => 'Enter',
                'strPad' => 'Spawn',
            ])
            ->values()
            ->all();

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
                    'img' => $this->gameImageFilename($post->featured_image),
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
            'Shops' => $shops,
            'Enhancements' => config('gamenews.enhancements', []),
            'PvP' => config('gamenews.pvp', []),
            'Adventures' => $adventures,
        ]);
    }

    /**
     * The GameMenu SWF prepends gamefiles/gameMenu/images/ itself.
     * Accept a filename, a relative path, or an existing full URL, but return
     * only the final filename so paths are never duplicated in Flash.
     */
    private function gameImageFilename(?string $image): string
    {
        $image = trim((string) $image);

        if ($image === '') {
            return '';
        }

        $path = parse_url($image, PHP_URL_PATH);
        $path = is_string($path) && $path !== '' ? $path : $image;
        $filename = basename(str_replace('\\', '/', $path));

        return in_array($filename, ['', '.', '..'], true) ? '' : $filename;
    }
}
