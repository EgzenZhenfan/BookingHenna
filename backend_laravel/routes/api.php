<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\API\AuthController;
use App\Http\Controllers\API\MitraController;
use App\Http\Controllers\API\ProdukController;
use App\Http\Controllers\API\BookingController;

Route::post('/auth/register', [AuthController::class, 'register']);
Route::post('/auth/login', [AuthController::class, 'login']);

Route::get('/mitra', [MitraController::class, 'index']);
Route::get('/mitra/{id}', [MitraController::class, 'show']);

Route::get('/produk/all', [ProdukController::class, 'getAll']);
Route::get('/produk/mitra/{id_mitra}', [ProdukController::class, 'getByMitra']);
Route::get('/produk/{id}', [ProdukController::class, 'show']);

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/user/profile', function (Request $request) {
        return $request->user();
    });
    Route::post('/user/profile', [\App\Http\Controllers\API\UserController::class, 'update']);
    Route::put('/user/profile', [\App\Http\Controllers\API\UserController::class, 'update']);
    Route::put('/user/password', [\App\Http\Controllers\API\UserController::class, 'updatePassword']);
    Route::delete('/user/account', [\App\Http\Controllers\API\UserController::class, 'destroy']);
    Route::put('/mitra/profile', [MitraController::class, 'update']);

    // Produk (Mitra only logic is handled in controller)
    Route::post('/produk', [ProdukController::class, 'store']);
    Route::put('/produk/{id}', [ProdukController::class, 'update']);
    Route::delete('/produk/{id}', [ProdukController::class, 'destroy']);

    // Booking
    Route::post('/booking', [BookingController::class, 'store']);
    Route::get('/booking/user', [BookingController::class, 'getByUser']);
    Route::get('/booking/mitra', [BookingController::class, 'getByMitra']);
    Route::put('/booking/{id}/status', [BookingController::class, 'updateStatus']);
});
