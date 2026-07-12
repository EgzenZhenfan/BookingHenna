<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\User;
use App\Models\Mitra;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;

class AuthController extends Controller
{
    public function register(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'nama' => 'required|string|max:255',
            'email' => 'required|string|email|max:255|unique:users',
            'password' => 'required|string|min:6',
            'no_hp' => 'required|string|max:20',
            'role' => 'required|string|in:user,mitra',
            'nama_usaha' => 'required_if:role,mitra|string|max:255'
        ]);

        if ($validator->fails()) {
            return response()->json(['message' => $validator->errors()->first()], 400);
        }

        $user = User::create([
            'name' => $request->nama,
            'email' => $request->email,
            'password' => Hash::make($request->password),
            'no_hp' => $request->no_hp,
            'role' => $request->role
        ]);

        if ($request->role === 'mitra') {
            Mitra::create([
                'user_id' => $user->id,
                'nama_usaha' => $request->nama_usaha ?? ($user->name . ' Henna')
            ]);
        }

        return response()->json([
            'message' => 'User registered successfully',
            'userId' => $user->id
        ], 201);
    }

    public function login(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|email',
            'password' => 'required'
        ]);

        if ($validator->fails()) {
            return response()->json(['message' => $validator->errors()->first()], 400);
        }

        $user = User::where('email', $request->email)->first();

        if (!$user || !Hash::check($request->password, $user->password)) {
            return response()->json(['message' => 'Invalid credentials'], 400);
        }

        $token = $user->createToken('auth_token')->plainTextToken;

        $mitraId = null;
        if ($user->role === 'mitra') {
            $mitra = Mitra::where('user_id', $user->id)->first();
            if ($mitra) {
                $mitraId = $mitra->id;
            }
        }

        return response()->json([
            'token' => $token,
            'user' => [
                'id_user' => $user->id,
                'nama' => $user->name,
                'email' => $user->email,
                'no_hp' => $user->no_hp,
                'role' => $user->role,
                'foto' => $user->foto,
                'id_mitra' => $mitraId
            ]
        ]);
    }
}
