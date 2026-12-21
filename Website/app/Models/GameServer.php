<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class GameServer extends Model
{
    protected $fillable = [
        'name', 'host', 'port', 'is_enabled', 'is_online', 'maintenance_message', 'display_order',
    ];

    protected function casts(): array
    {
        return [
            'port' => 'integer',
            'is_enabled' => 'boolean',
            'is_online' => 'boolean',
            'display_order' => 'integer',
        ];
    }
}
