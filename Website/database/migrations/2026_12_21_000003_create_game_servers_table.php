<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('game_servers', function (Blueprint $table): void {
            $table->id();
            $table->string('name', 80)->unique();
            $table->string('host', 190);
            $table->unsignedSmallInteger('port')->default(5588);
            $table->boolean('is_enabled')->default(false)->index();
            $table->boolean('is_online')->default(false)->index();
            $table->string('maintenance_message', 255)->nullable();
            $table->unsignedSmallInteger('display_order')->default(0);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('game_servers');
    }
};
