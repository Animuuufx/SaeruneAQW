<?php

use App\Http\Controllers\WebsiteController;
use App\Http\Controllers\AuthController;
use Illuminate\Support\Facades\Route;

Route::get('/', [WebsiteController::class, 'home'])->name('home');
Route::get('/news', [WebsiteController::class, 'news'])->name('news.index');
Route::get('/news/{post:slug}', [WebsiteController::class, 'showNews'])->name('news.show');
Route::get('/wiki', [WebsiteController::class, 'wiki'])->name('wiki');
Route::get('/play', [WebsiteController::class, 'play'])->name('play');

Route::middleware('guest')->group(function (): void {
    Route::get('/login', [AuthController::class, 'showLogin'])->name('login');
    Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:10,1')->name('login.store');
    Route::get('/register', [AuthController::class, 'showRegister'])->name('register');
    Route::post('/register', [AuthController::class, 'register'])->middleware('throttle:5,1')->name('register.store');
});

Route::middleware('auth')->group(function (): void {
    Route::get('/account', [WebsiteController::class, 'dashboard'])->name('account.dashboard');
    Route::post('/logout', [AuthController::class, 'logout'])->name('logout');
});

Route::prefix('admin')->name('admin.')->middleware(['auth', 'access.level:40'])->group(function (): void {
    Route::get('/', [WebsiteController::class, 'admin'])->name('dashboard');
});
