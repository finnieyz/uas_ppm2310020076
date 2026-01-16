<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Room;
use App\Models\Guest;
use App\Models\Payment;
use App\Models\TransactionDetail;

class TestController extends Controller
{
    public function test()
    {
        return response()->json(['message' => 'TestController berhasil!']);
    }
// --- ROOMS ---
    public function storeRoom(Request $request)
    {
        
        $request->validate([
            'room_number' => 'required|unique:rooms',
            'room_type' => 'required|in:Standard,Deluxe,Suite',
            'price_per_night' => 'required|numeric|min:0',
        ]);
        return Room::create($request->all());
    }

    public function deleteRoom($id)
    {
        Room::destroy($id);
        return response()->json(['message' => 'Room deleted']);
    }

    // --- GUESTS ---
    public function storeGuest(Request $request)
    {
        $request->validate([
            'name' => 'required',
            'phone' => 'required',
            'identity_number' => 'required|unique:guests',
        ]);
        return Guest::create($request->all());
    }

    public function deleteGuest($id)
    {
        Guest::destroy($id);
        return response()->json(['message' => 'Guest deleted']);
    }

    // --- PAYMENTS ---
    public function storePayment(Request $request)
    {
        $request->validate([
            'guest_id' => 'required|exists:guests,id',
            'total_amount' => 'required|numeric|min:0',
            'payment_method' => 'required|in:cash,transfer,credit_card',
        ]);
        return Payment::create($request->all());
    }

    public function deletePayment($id)
    {
        Payment::destroy($id);
        return response()->json(['message' => 'Payment deleted']);
    }

    // --- TRANSACTION DETAILS ---
    public function storeTransactionDetail(Request $request)
    {
        $request->validate([
            'payment_id' => 'required|exists:payments,id',
            'room_id' => 'required|exists:rooms,id',
            'check_in' => 'required|date',
            'check_out' => 'required|date|after:check_in',
            'nights' => 'required|integer|min:1',
            'room_total' => 'required|numeric|min:0',
        ]);
        return TransactionDetail::create($request->all());
    }

    public function deleteTransactionDetail($id)
    {
        TransactionDetail::destroy($id);
        return response()->json(['message' => 'Transaction detail deleted']);
    }
}
