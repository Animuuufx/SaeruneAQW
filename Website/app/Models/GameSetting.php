<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class GameSetting extends Model
{
    protected $table = 'settings_login';
    public $timestamps = false;
    protected $fillable = ['key', 'value', 'group_name'];

    public function getKeyAttribute(): string
    {
        return (string) ($this->attributes['name'] ?? '');
    }

    public function setKeyAttribute(string $value): void
    {
        $this->attributes['name'] = $value;
    }

    public function getGroupNameAttribute(): string
    {
        return (string) ($this->attributes['location'] ?? 'game');
    }

    public function setGroupNameAttribute(string $value): void
    {
        $allowed = ['loader', 'game', 'wiki'];
        $this->attributes['location'] = in_array($value, $allowed, true) ? $value : 'game';
    }

    public static function valueFor(string $key, mixed $fallback = null): mixed
    {
        $value = static::query()->where('name', $key)->value('value');

        return $value === null ? $fallback : $value;
    }
}
