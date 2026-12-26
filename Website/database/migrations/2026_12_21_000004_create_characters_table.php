<?php

use Illuminate\Database\Migrations\Migration;

return new class extends Migration
{
    public function up(): void
    {
        // The legacy AQW schema stores the character directly in users.
        // Do not create a parallel characters table.
    }

    public function down(): void
    {
        // Nothing to remove.
    }
};
