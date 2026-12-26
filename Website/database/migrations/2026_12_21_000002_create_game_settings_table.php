<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // settings_login is part of the imported emulator schema. The SQLite
        // table is only a minimal test fixture; production must use the real table.
        if (Schema::getConnection()->getDriverName() === 'sqlite' && !Schema::hasTable('settings_login')) {
            Schema::create('settings_login', function (Blueprint $table): void {
                $table->increments('id');
                $table->string('name', 50);
                $table->string('value', 50)->default('');
                $table->enum('location', ['loader', 'game', 'wiki'])->default('game');
                $table->unique('name');
            });
        }
    }

    public function down(): void
    {
        // This migration no longer owns the production settings_login table.
    }
};
