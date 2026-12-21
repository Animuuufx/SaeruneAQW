<?php

use Illuminate\Support\Facades\Artisan;

Artisan::command('saerune:about', function (): void {
    $this->info('Saerune website and game HTTP API foundation.');
})->purpose('Display the Saerune application identity.');
