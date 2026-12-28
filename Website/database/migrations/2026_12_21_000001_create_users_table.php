<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        $driver = DB::connection()->getDriverName();

        // Production uses the complete legacy schema from the repository SQL dump.
        // The small SQLite variant below exists only so automated website tests can run.
        if (!Schema::hasTable('users') && $driver === 'sqlite') {
            Schema::create('users', function (Blueprint $table): void {
                $table->id();
                $table->string('Name', 32)->unique();
                $table->string('Hash', 70);
                // Deliberately has no database default to mirror stricter imported schemas.
                $table->text('HouseInfo');
                $table->unsignedTinyInteger('Access')->default(1);
                $table->unsignedTinyInteger('ActivationFlag')->default(5);
                $table->string('Email', 64);
                $table->unsignedTinyInteger('Level')->default(1);
                $table->unsignedInteger('Gold')->default(0);
                $table->unsignedInteger('Coins')->default(0);
                $table->unsignedInteger('Exp')->default(0);
                $table->char('Gender', 1)->default('M');
                $table->unsignedInteger('HairID')->default(1);
                $table->dateTime('DateCreated')->nullable();
                $table->dateTime('LastLogin')->nullable();
            });
        }

        foreach (['users', 'servers', 'settings_login'] as $requiredTable) {
            if (!Schema::hasTable($requiredTable) && $driver !== 'sqlite') {
                throw new \RuntimeException(
                    "The Saerune game database is missing {$requiredTable}. Import aqworlds_mysql_26_10_fixed.sql before running website migrations."
                );
            }
        }
    }

    public function down(): void
    {
        // Never drop the emulator's users table during a Laravel rollback.
    }
};
