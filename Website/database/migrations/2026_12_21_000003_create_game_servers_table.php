<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // servers is owned by the imported emulator schema. This fallback
        // only provides the same relevant columns to the SQLite test database.
        if (DB::connection()->getDriverName() === 'sqlite' && !Schema::hasTable('servers')) {
            Schema::create('servers', function (Blueprint $table): void {
                $table->increments('id');
                $table->string('Name', 64)->default('Server');
                $table->char('IP', 18)->default('0.0.0.0');
                $table->boolean('Online')->default(false);
                $table->integer('Status')->default(1);
                $table->boolean('Upgrade')->default(false);
                $table->integer('Chat')->default(2);
                $table->unsignedMediumInteger('Count')->default(0);
                $table->unsignedMediumInteger('Level')->default(1);
                $table->unsignedMediumInteger('Max')->default(500);
                $table->text('MOTD');
                $table->integer('Port')->default(5588);
            });
        }
    }

    public function down(): void
    {
        // This migration no longer owns the production servers table.
    }
};
