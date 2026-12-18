<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\BookController;
use App\Http\Controllers\Api\PublisherController;
use Illuminate\Support\Facades\Route;

Route::prefix('auth')->group(function () {
    Route::post('register', [AuthController::class, 'register']);
    Route::post('login', [AuthController::class, 'login']);
    Route::middleware('auth:sanctum')->group(function () {
        Route::get('me', [AuthController::class, 'me']);
        Route::post('logout', [AuthController::class, 'logout']);
    });
});
Route::get('publishers', [PublisherController::class, 'index']);
Route::get('publishers/{publisher}', [PublisherController::class, 'show']);
Route::get('books', [BookController::class, 'index']);
Route::get('books/{book}', [BookController::class, 'show']);
Route::get('books/{book}/cover', [BookController::class, 'cover']);
Route::middleware('auth:sanctum')->group(function () {
    Route::post('publishers', [PublisherController::class, 'store']);
    Route::match(['put', 'patch'], 'publishers/{publisher}', [PublisherController::class, 'update']);
    Route::delete('publishers/{publisher}', [PublisherController::class, 'destroy']);
    Route::post('books', [BookController::class, 'store']);
    Route::match(['put', 'patch'], 'books/{book}', [BookController::class, 'update']);
    Route::delete('books/{book}',[BookController::class, 'destroy']);
});
