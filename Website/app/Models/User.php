<?php

namespace App\Models;

use Carbon\Carbon;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Illuminate\Support\Facades\Hash;

class User extends Authenticatable
{
    use HasFactory, Notifiable;

    protected $table = 'users';
    public $timestamps = false;

    /**
     * Required by some imported versions of the legacy users table.
     * The emulator expects an empty house inventory for a new account.
     */
    protected $attributes = [
        'HouseInfo' => '',
    ];

    protected $fillable = [
        'username', 'email', 'password', 'access_level', 'is_active',
    ];

    protected $hidden = ['Hash', 'remember_token'];

    protected function casts(): array
    {
        return [
            'id' => 'integer',
            'Access' => 'integer',
            'ActivationFlag' => 'integer',
            'Level' => 'integer',
            'Gold' => 'integer',
            'Coins' => 'integer',
        ];
    }

    public function getUsernameAttribute(): string
    {
        return (string) ($this->attributes['Name'] ?? '');
    }

    public function setUsernameAttribute(string $value): void
    {
        $this->attributes['Name'] = $value;
    }

    public function getEmailAttribute(): string
    {
        return (string) ($this->attributes['Email'] ?? '');
    }

    public function setEmailAttribute(string $value): void
    {
        $this->attributes['Email'] = $value;
    }

    public function getPasswordAttribute(): string
    {
        return (string) ($this->attributes['Hash'] ?? '');
    }

    public function setPasswordAttribute(string $value): void
    {
        $this->attributes['Hash'] = Hash::make($value);
    }

    public function getAuthPassword(): string
    {
        return (string) ($this->attributes['Hash'] ?? '');
    }

    public function getAuthPasswordName(): string
    {
        return 'Hash';
    }

    public function getAccessLevelAttribute(): int
    {
        return (int) ($this->attributes['Access'] ?? 0);
    }

    public function setAccessLevelAttribute(int $value): void
    {
        $this->attributes['Access'] = $value;
    }

    public function getIsActiveAttribute(): bool
    {
        return (int) ($this->attributes['ActivationFlag'] ?? 0) > 0;
    }

    public function setIsActiveAttribute(bool|int $value): void
    {
        $this->attributes['ActivationFlag'] = $value ? 5 : 0;
    }

    public function getLastLoginAtAttribute(): ?Carbon
    {
        $value = $this->attributes['LastLogin'] ?? null;

        return $value ? Carbon::parse($value) : null;
    }

    public function getCreatedAtAttribute(): ?Carbon
    {
        $value = $this->attributes['DateCreated'] ?? null;

        return $value ? Carbon::parse($value) : null;
    }

    public function getGenderAttribute(): string
    {
        return (string) ($this->attributes['Gender'] ?? 'M');
    }

    public function getLevelAttribute(): int
    {
        return (int) ($this->attributes['Level'] ?? 1);
    }

    public function getGoldAttribute(): int
    {
        return (int) ($this->attributes['Gold'] ?? 0);
    }

    public function getCoinsAttribute(): int
    {
        return (int) ($this->attributes['Coins'] ?? 0);
    }

    public function newsPosts(): HasMany
    {
        return $this->hasMany(NewsPost::class, 'author_id');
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
