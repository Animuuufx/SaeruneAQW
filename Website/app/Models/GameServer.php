<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class GameServer extends Model
{
    protected $table = 'servers';
    public $timestamps = false;

    protected $fillable = [
        'name', 'host', 'port', 'is_enabled', 'is_online', 'maintenance_message', 'display_order',
    ];

    public function getNameAttribute(): string
    {
        return (string) ($this->attributes['Name'] ?? '');
    }

    public function setNameAttribute(string $value): void
    {
        $this->attributes['Name'] = $value;
    }

    public function getHostAttribute(): string
    {
        return (string) ($this->attributes['IP'] ?? '');
    }

    public function setHostAttribute(string $value): void
    {
        $this->attributes['IP'] = $value;
    }

    public function getPortAttribute(): int
    {
        return (int) ($this->attributes['Port'] ?? 5588);
    }

    public function setPortAttribute(int $value): void
    {
        $this->attributes['Port'] = $value;
    }

    public function getIsEnabledAttribute(): bool
    {
        return (int) ($this->attributes['Status'] ?? 1) >= 2;
    }

    public function setIsEnabledAttribute(bool|int $value): void
    {
        $this->attributes['Status'] = $value ? 2 : 1;
    }

    public function getIsOnlineAttribute(): bool
    {
        return (bool) ($this->attributes['Online'] ?? false);
    }

    public function setIsOnlineAttribute(bool|int $value): void
    {
        $this->attributes['Online'] = $value ? 1 : 0;
    }

    public function getMaintenanceMessageAttribute(): ?string
    {
        return $this->attributes['MOTD'] ?? null;
    }

    public function setMaintenanceMessageAttribute(?string $value): void
    {
        $this->attributes['MOTD'] = $value ?? '';
    }

    public function getDisplayOrderAttribute(): int
    {
        return (int) ($this->attributes['id'] ?? 0);
    }

    public function setDisplayOrderAttribute(mixed $value): void
    {
        // The legacy servers table orders records by id; it has no order column.
    }
}
