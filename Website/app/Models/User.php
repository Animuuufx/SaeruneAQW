<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;

class User extends Authenticatable
{
    use HasFactory, Notifiable;

    protected $fillable = [
        'username', 'email', 'password', 'access_level', 'is_active', 'last_login_at',
    ];

    protected $hidden = ['password', 'remember_token'];

    protected function casts(): array
    {
        return [
            'password' => 'hashed',
            'access_level' => 'integer',
            'is_active' => 'boolean',
            'last_login_at' => 'datetime',
        ];
    }

    public function characters(): HasMany
    {
        return $this->hasMany(Character::class);
    }

    public function gameSessions(): HasMany
    {
        return $this->hasMany(GameSession::class);
    }

    public function newsPosts(): HasMany
    {
        return $this->hasMany(NewsPost::class, 'author_user_id');
    }

    public function isStaff(): bool
    {
        return $this->access_level >= 40;
    }

    public function canManageNews(): bool
    {
        return $this->access_level >= 60;
    }

    public function getStaffTitleAttribute(): ?string
    {
        return match (true) {
            $this->access_level >= 100 => 'Owner',
            $this->access_level >= 60 => 'Administrator',
            $this->access_level >= 40 => 'Moderator',
            default => null,
        };
    }
}
