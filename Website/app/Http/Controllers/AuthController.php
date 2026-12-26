<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    public function showLogin()
    {
        return view('auth.login');
    }

    public function login(Request $request)
    {
        $request->validate([
            'login' => ['required', 'string', 'max:120'],
            'password' => ['required', 'string'],
        ]);

        $identifier = trim($request->string('login')->toString());
        $user = User::query()
            ->where('Name', $identifier)
            ->orWhere('Email', $identifier)
            ->first();

        if (!$user || !$user->is_active || !Hash::check($request->input('password'), $user->getAuthPassword())) {
            throw ValidationException::withMessages([
                'login' => 'The username/email or password was not accepted.',
            ]);
        }

        $user->LastLogin = now()->format('Y-m-d H:i:s');
        $user->save();

        // The legacy users table has no remember-token column.
        Auth::login($user, false);
        $request->session()->regenerate();

        return redirect()->intended(route('account.dashboard'));
    }

    public function showRegister()
    {
        return view('auth.register');
    }

    public function register(Request $request)
    {
        $data = $request->validate([
            'username' => ['required', 'string', 'min:3', 'max:32', 'alpha_dash', Rule::unique('users', 'Name')],
            'email' => ['required', 'email', 'max:64', Rule::unique('users', 'Email')],
            'password' => ['required', 'string', 'min:10', 'confirmed'],
        ]);

        $user = User::create([
            'username' => $data['username'],
            'email' => $data['email'],
            'password' => $data['password'],
        ]);

        Auth::login($user, false);
        $request->session()->regenerate();

        return redirect()->route('account.dashboard')->with('status', 'Your Saerune account has been created.');
    }

    public function logout(Request $request)
    {
        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('home');
    }
}
