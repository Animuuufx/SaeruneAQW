<?php

namespace Tests\Feature;

use App\Models\NewsPost;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class NewsImageDisplayTest extends TestCase
{
    use RefreshDatabase;

    public function test_featured_image_is_visible_on_the_article_homepage_and_news_listing(): void
    {
        NewsPost::query()->create([
            'title' => 'Saerune Welcome',
            'slug' => 'saerune-welcome',
            'excerpt' => 'A new adventure begins.',
            'content' => 'Welcome to Saerune.',
            'featured_image' => 'saerune-welcome-545x307.jpg',
            'is_published' => true,
            'published_at' => now()->subMinute(),
        ]);

        foreach (['/news/saerune-welcome', '/news', '/'] as $url) {
            $this->get($url)
                ->assertOk()
                ->assertSee('gamefiles/gameMenu/images/saerune-welcome-545x307.jpg', false);
        }
    }
}
