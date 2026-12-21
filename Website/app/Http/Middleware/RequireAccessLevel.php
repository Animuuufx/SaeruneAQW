<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class RequireAccessLevel
{
    public function handle(Request $request, Closure $next, int $minimumLevel = 40): Response
    {
        abort_unless(
            $request->user()
                && $request->user()->is_active
                && $request->user()->access_level >= $minimumLevel,
            403
        );

        return $next($request);
    }
}
