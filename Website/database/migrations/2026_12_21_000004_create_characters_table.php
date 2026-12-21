<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('characters', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('character_name', 24)->unique();
            $table->unsignedSmallInteger('level')->default(1);
            $table->unsignedBigInteger('experience')->default(0);
            $table->unsignedBigInteger('gold')->default(0);
            $table->unsignedBigInteger('coins')->default(0);
            $table->string('class_name', 80)->default('Warrior');
            $table->string('gender', 12)->default('M');
            $table->string('map_name', 100)->default('battleon');
            $table->timestamps();
            $table->index(['user_id', 'character_name']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('characters');
    }
};
