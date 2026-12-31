<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class NewsPost extends Model
{
    protected $table = 'news_posts';

    protected $fillable = [
        'author_id', 'title', 'slug', 'excerpt', 'content', 'featured_image',
        'is_published', 'published_at',
    ];

    protected function casts(): array
    {
        return ['is_published' => 'boolean', 'published_at' => 'datetime'];
    }

    public function getBodyAttribute(): string
    {
        return (string) ($this->attributes['content'] ?? '');
    }

    public function setBodyAttribute(string $value): void
    {
        $this->attributes['content'] = $value;
    }

    /**
     * Resolve a featured image filename from the shared GameMenu image directory.
     * Full HTTP(S) URLs remain supported for website-only hosted images.
     */
    public function getFeaturedImageUrlAttribute(): ?string
    {
        $image = trim((string) ($this->attributes['featured_image'] ?? ''));

        if ($image === '') {
            return null;
        }

        if (preg_match('~^https?://~i', $image) === 1) {
            return $image;
        }

        $path = parse_url($image, PHP_URL_PATH);
        $filename = basename(str_replace('\\', '/', is_string($path) && $path !== '' ? $path : $image));

        if (in_array($filename, ['', '.', '..'], true)) {
            return null;
        }

        return asset('gamefiles/gameMenu/images/'.$filename);
    }

    public function author(): BelongsTo
    {
        return $this->belongsTo(User::class, 'author_id');
    }
}
