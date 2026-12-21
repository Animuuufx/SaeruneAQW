<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class GameSetting extends Model
{
    protected $fillable = ['key', 'value', 'group_name'];

    public static function valueFor(string $key, mixed $fallback = null): mixed
    {
        $value = static::query()->where('key', $key)->value('value');

        return $value === null ? $fallback : $value;
    }
}
