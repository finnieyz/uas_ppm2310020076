<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\HotelController;
use App\Http\Controllers\Api\TestController;
use App\Http\Controllers\Api\RoomController;
use App\Http\Controllers\Api\GuestController;
use App\Http\Controllers\Api\PaymentController;
use App\Http\Controllers\Api\TransactionDetailController;

Route::get('/test', [TestController::class, 'test']);

Route::prefix('hotel')->group(function () {
    Route::post('/transaction', [HotelController::class, 'store']);
    Route::get('/invoice/{paymentId}', [HotelController::class, 'getInvoice']);

    // Rooms CRUD
    Route::prefix('service2310020076')->group(function () {
        Route::get('/rooms', [RoomController::class, 'index']);
        Route::get('/rooms/{id}', [RoomController::class, 'show']);
        Route::post('/rooms', [RoomController::class, 'store']);
        Route::put('/rooms/{id}', [RoomController::class, 'update']);
        Route::delete('/rooms/{id}', [RoomController::class, 'destroy']);
    });


    // Guests CRUD
    Route::get('/guests', [GuestController::class, 'index']);
    Route::post('/guests', [GuestController::class, 'store']);
    Route::get('/guests/{id}', [GuestController::class, 'show']);
    Route::put('/guests/{id}', [GuestController::class, 'update']);
    Route::delete('/guests/{id}', [GuestController::class, 'destroy']);
    
    // Payments CRUD
    Route::get('/payments', [PaymentController::class, 'index']);
    Route::post('/payments', [PaymentController::class, 'store']);
    Route::get('/payments/{id}', [PaymentController::class, 'show']);
    Route::put('/payments/{id}', [PaymentController::class, 'update']);
    Route::delete('/payments/{id}', [PaymentController::class, 'destroy']);
    
    // Transaction Details CRUD
    Route::get('/transaction-details', [TransactionDetailController::class, 'index']);
    Route::post('/transaction-details', [TransactionDetailController::class, 'store']);
    Route::get('/transaction-details/{id}', [TransactionDetailController::class, 'show']);
    Route::put('/transaction-details/{id}', [TransactionDetailController::class, 'update']);
    Route::delete('/transaction-details/{id}', [TransactionDetailController::class, 'destroy']);
});
// Endpoint uji CRUD (untuk development)
Route::prefix('test')->group(function () {
    // Rooms
    Route::post('/room', [TestController::class, 'storeRoom']);
    Route::delete('/room/{id}', [TestController::class, 'deleteRoom']);

    // Guests
    Route::post('/guest', [TestController::class, 'storeGuest']);
    Route::delete('/guest/{id}', [TestController::class, 'deleteGuest']);

    // Payments
    Route::post('/payment', [TestController::class, 'storePayment']);
    Route::delete('/payment/{id}', [TestController::class, 'deletePayment']);

    // Transaction Details
    Route::post('/transaction-detail', [TestController::class, 'storeTransactionDetail']);
    Route::delete('/transaction-detail/{id}', [TestController::class, 'deleteTransactionDetail']);
});
