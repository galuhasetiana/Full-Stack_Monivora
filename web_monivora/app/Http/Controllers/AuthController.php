<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;

class AuthController extends Controller
{
    public function login(Request $request)
    {
        $response = Http::post(
            env('API_URL').'/login',
            [
                'email' => $request->email,
                'password' => $request->password,
            ]
        );

        $data = $response->json();

        if (!$response->successful()) {

            return back()->withErrors([
                'email' => $data['message'] ?? 'Login gagal'
            ])->withInput();
        }

        session([
            'token' => $data['data']['token'],
            'user' => $data['data']['user']
        ]);

        return redirect()->route('dashboard');
    }

    public function logout()
    {
        $token = session('token');

        Http::withToken($token)
            ->post(env('API_URL').'/logout');

        session()->flush();

        return redirect()->route('login');
    }

    public function register(Request $request)
{
    $response = Http::post(
        env('API_URL').'/register',
        [
            'name' => $request->name,
            'email' => $request->email,
            'password' => $request->password,
            'password_confirmation' => $request->password_confirmation,
        ]
    );

    $data = $response->json();

    if (!$response->successful()) {
     dd($data['errors']['email']);
}

    session([
        'token' => $data['data']['token'],
        'user' => $data['data']['user']
    ]);

    return redirect()->route('dashboard');
}
}