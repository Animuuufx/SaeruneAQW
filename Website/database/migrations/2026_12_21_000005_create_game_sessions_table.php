<?php

use Illuminate\Database\Migrations\Migration;

return new class extends Migration
{
    public function up(): void
    {
        // SmartFox authentication uses the bcrypt value in users.Hash.
        // No separate website game_sessions table is required.
    }

    public function down(): void
    {
        // Nothing to remove.
    }
};
