<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\{Guest, Payment, TransactionDetail, Room};

class HotelController extends Controller
{
    public function store(Request $request)
    {
        $request->validate([
            'guest.name' => 'required|string',
            'guest.phone' => 'required|string',
            'guest.identity_number' => 'required|unique:guests,identity_number',
            'payment.payment_method' => 'required|in:cash,transfer,credit_card',
            'details' => 'required|array|min:1',
            'details.*.room_id' => 'required|exists:rooms,id',
            'details.*.check_in' => 'required|date',
            'details.*.check_out' => 'required|date|after:details.*.check_in',
        ]);

        $guest = Guest::create($request->guest);

        $total = 0;
        $detailsToSave = [];
        foreach ($request->details as $d) {
            $room = Room::findOrFail($d['room_id']);
            $nights = (strtotime($d['check_out']) - strtotime($d['check_in'])) / 86400;
            $roomTotal = $room->price_per_night * $nights;
            $total += $roomTotal;
            $detailsToSave[] = [
                'room_id' => $d['room_id'],
                'check_in' => $d['check_in'],
                'check_out' => $d['check_out'],
                'nights' => $nights,
                'room_total' => $roomTotal,
            ];
        }

        $payment = $guest->payments()->create([
            'total_amount' => $total,
            'payment_method' => $request->payment['payment_method'],
            'status' => 'paid',
            'paid_at' => now(),
        ]);

        foreach ($detailsToSave as $detail) {
            $payment->transactionDetails()->create($detail);
            Room::where('id', $detail['room_id'])->update(['status' => 'occupied']);
        }

        return response()->json([
            'message' => 'Transaksi berhasil',
            'payment_id' => $payment->id
        ], 201);
    }

    public function getInvoice($paymentId)
    {
        $payment = Payment::with(['guest', 'transactionDetails.room'])
            ->findOrFail($paymentId);
        return response()->json($payment);
    }
}
