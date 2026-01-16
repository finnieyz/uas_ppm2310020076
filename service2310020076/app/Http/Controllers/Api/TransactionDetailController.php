<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\TransactionDetail;
use App\Models\Room; // Tambahkan import Model Room
use Illuminate\Http\Request;
use Carbon\Carbon; // Import Carbon

class TransactionDetailController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $transactionDetails = TransactionDetail::with(['payment.guest', 'room'])
            ->orderBy('created_at', 'desc')
            ->get();
        return response()->json($transactionDetails);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $validated = $request->validate([
            'payment_id' => 'required|exists:payments,id',
            'room_id' => 'required|exists:rooms,id',
            'check_in' => 'required|date',
            'check_out' => 'required|date|after:check_in',
            'nights' => 'nullable|integer|min:1',
            'room_total' => 'nullable|numeric|min:0',
        ]);

        // 1. Hitung malam (nights) jika tidak dikirim
        if (!isset($validated['nights'])) {
            $checkIn = Carbon::parse($validated['check_in']);
            $checkOut = Carbon::parse($validated['check_out']);
            $validated['nights'] = $checkIn->diffInDays($checkOut);
        }

        // 2. Hitung total harga jika tidak dikirim
        $room = Room::findOrFail($validated['room_id']); // Ambil data kamar

        if (!isset($validated['room_total'])) {
            $validated['room_total'] = $room->price_per_night * $validated['nights'];
        }

        // 3. Simpan Transaksi
        $transactionDetail = TransactionDetail::create($validated);

        // --- TAMBAHAN PENTING ---
        // 4. Update status kamar menjadi 'occupied' (Terisi)
        $room->update(['status' => 'occupied']);
        // ------------------------

        $transactionDetail->load(['payment.guest', 'room']);

        return response()->json($transactionDetail, 201);
    }

    /**
     * Display the specified resource.
     */
    public function show($id)
    {
        $transactionDetail = TransactionDetail::with(['payment.guest', 'room'])
            ->findOrFail($id);
        return response()->json($transactionDetail);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, $id)
    {
        $transactionDetail = TransactionDetail::findOrFail($id);

        $validated = $request->validate([
            'payment_id' => 'sometimes|required|exists:payments,id',
            'room_id' => 'sometimes|required|exists:rooms,id',
            'check_in' => 'sometimes|required|date',
            'check_out' => 'sometimes|required|date|after:check_in',
            'nights' => 'nullable|integer|min:1',
            'room_total' => 'nullable|numeric|min:0',
        ]);

        // Cek jika ganti kamar, kamar lama harus jadi available dulu (Opsional logic)
        if (isset($validated['room_id']) && $validated['room_id'] != $transactionDetail->room_id) {
            // Kamar lama jadi available
            $oldRoom = Room::find($transactionDetail->room_id);
            if ($oldRoom) $oldRoom->update(['status' => 'available']);

            // Kamar baru jadi occupied
            $newRoom = Room::find($validated['room_id']);
            if ($newRoom) $newRoom->update(['status' => 'occupied']);
        }

        // Recalculate nights if check_in or check_out changed
        if (isset($validated['check_in']) || isset($validated['check_out'])) {
            $checkIn = Carbon::parse($validated['check_in'] ?? $transactionDetail->check_in);
            $checkOut = Carbon::parse($validated['check_out'] ?? $transactionDetail->check_out);
            $validated['nights'] = $checkIn->diffInDays($checkOut);
        }

        // Recalculate room_total if room_id, nights, or check dates changed
        if (isset($validated['room_id']) || isset($validated['nights']) || isset($validated['check_in']) || isset($validated['check_out'])) {
            $roomId = $validated['room_id'] ?? $transactionDetail->room_id;
            $nights = $validated['nights'] ?? $transactionDetail->nights;
            $room = Room::findOrFail($roomId);
            $validated['room_total'] = $room->price_per_night * $nights;
        }

        $transactionDetail->update($validated);
        $transactionDetail->load(['payment.guest', 'room']);

        return response()->json($transactionDetail);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy($id)
    {
        $transactionDetail = TransactionDetail::findOrFail($id);

        // Simpan ID kamar sebelum dihapus
        $roomId = $transactionDetail->room_id;

        $transactionDetail->delete();

        // --- TAMBAHAN BAGUS ---
        // Kembalikan status kamar jadi 'available' jika transaksi dihapus
        $room = Room::find($roomId);
        if ($room) {
            $room->update(['status' => 'available']);
        }
        // ---------------------

        return response()->json(null, 204);
    }
}
