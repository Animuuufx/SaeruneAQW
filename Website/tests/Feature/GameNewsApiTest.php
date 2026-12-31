<?php

namespace Tests\Feature;

use App\Models\NewsPost;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

class GameNewsApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_game_news_endpoint_returns_the_expected_payload_and_published_posts(): void
    {
        Schema::create('shops', function (Blueprint $table): void {
            $table->increments('id');
            $table->string('Name', 32);
            $table->boolean('gameMenu')->default(0);
        });

        Schema::create('maps', function (Blueprint $table): void {
            $table->increments('id');
            $table->string('Name', 32);
            $table->boolean('gameMenu')->default(0);
        });

        DB::table('shops')->insert([
            ['id' => 1, 'Name' => 'Wheel Shop', 'gameMenu' => 1],
            ['id' => 3, 'Name' => 'Seasonal Shop', 'gameMenu' => 1],
        ]);
        DB::table('shops')->insert(['id' => 2, 'Name' => 'Wheel Tickets']);

        DB::table('maps')->insert([
            ['id' => 1, 'Name' => 'faroff', 'gameMenu' => 1],
            ['id' => 3, 'Name' => 'deadlock', 'gameMenu' => 1],
        ]);
        DB::table('maps')->insert(['id' => 2, 'Name' => 'newbie']);

        NewsPost::query()->create([
            'title' => 'Saerune Launch',
            'slug' => 'saerune-launch',
            'excerpt' => 'Welcome to Saerune.',
            'content' => 'The world is open.',
            'featured_image' => 'gameMenu/images/saerune-launch.jpg',
            'is_published' => true,
            'published_at' => now()->subMinute(),
        ]);

        NewsPost::query()->create([
            'title' => 'Unpublished Draft',
            'slug' => 'unpublished-draft',
            'content' => 'This should not be returned.',
            'is_published' => false,
        ]);

        NewsPost::query()->create([
            'title' => 'Future News',
            'slug' => 'future-news',
            'content' => 'This should not be returned yet.',
            'is_published' => true,
            'published_at' => now()->addDay(),
        ]);

        $response = $this->getJson('/api/data/gamenews?id=1228');

        $response->assertOk()
            ->assertJsonStructure([
                'News' => [
                    ['label', 'img', 'button1' => ['label', 'strAction', 'strString']],
                ],
                'Upholder' => ['enabled', 'img'],
                'Game Menu',
                'Shops',
                'Enhancements',
                'PvP',
                'Adventures',
            ])
            ->assertJsonPath('News.0.label', 'Saerune Launch')
            ->assertJsonPath('News.0.img', 'saerune-launch.jpg')
            ->assertJsonPath('News.0.button1.strAction', 'NavigateURL')
            ->assertJsonPath('Game Menu.0.text', 'Battleon')
            ->assertJsonPath('Game Menu.0.strString', 'faroff')
            ->assertJsonPath('Shops.0.text', 'Wheel Shop')
            ->assertJsonPath('Shops.0.intID', 1)
            ->assertJsonPath('Shops.1.text', 'Seasonal Shop')
            ->assertJsonPath('Shops.1.intID', 3)
            ->assertJsonPath('PvP.0.strString', 'deadlock')
            ->assertJsonPath('Adventures.0.text', 'Faroff')
            ->assertJsonPath('Adventures.0.strString', 'faroff')
            ->assertJsonPath('Adventures.1.text', 'Deadlock')
            ->assertJsonPath('Adventures.1.strString', 'deadlock');

        $this->assertCount(1, $response->json('News'));
        $this->assertCount(2, $response->json('Shops'));
        $this->assertCount(1, $response->json('PvP'));
        $this->assertCount(2, $response->json('Adventures'));
        $this->assertSame([], $response->json('Enhancements'));
    }
}
