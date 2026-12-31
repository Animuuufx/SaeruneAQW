<?php

use App\Http\Controllers\Api\CharacterApiController;
use App\Http\Controllers\Api\GameConfigController;
use App\Http\Controllers\Api\GameNewsController;
use App\Http\Controllers\Api\GameLoginController;
use Illuminate\Support\Facades\Route;

Route::get('/data/gameversion', [GameConfigController::class, 'gameVersion'])->name('data.gameversion');
Route::get('/data/clientvars', [GameConfigController::class, 'clientVars'])->name('data.clientvars');
Route::get('/data/booklore', [GameConfigController::class, 'bookLore'])->name('data.booklore');
Route::get('/data/travelmap', [GameConfigController::class, 'travelMap'])->name('data.travelmap');
Route::get('/data/gamenews', GameNewsController::class)->name('data.gamenews');
Route::post('/login/now', GameLoginController::class)->middleware('throttle:10,1')->name('game.login');
Route::post('/char/{operation}', [CharacterApiController::class, 'handle'])
    ->where('operation', '[A-Za-z0-9_-]+')
    ->name('character.operation');
