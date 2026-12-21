<?php

use App\Models\User;
use Illuminate\Support\Facades\Artisan;

Artisan::command('saerune:about', function (): void {
    $this->info('Saerune website and game HTTP API foundation.');
})->purpose('Display the Saerune application identity.');

Artisan::command('saerune:grant-owner {username}', function (string $username): void {
    $user = User::query()->where('username', $username)->firstOrFail();
    $user->forceFill(['access_level' => 100])->save();

    $this->info("Owner access granted to {$user->username}.");
})->purpose('Promote an existing Saerune account to owner access.');
