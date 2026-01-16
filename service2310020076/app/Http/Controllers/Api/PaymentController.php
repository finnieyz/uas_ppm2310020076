<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Payment;
use Illuminate\Http\Request;

class PaymentController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $payments = Payment::with(['guest', 'transactionDetails.room'])
            ->orderBy('created_at', 'desc')
            ->get();
        return response()->json($payments);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $validated = $request->validate([
            'guest_id' => 'required|exists:guests,id',
            'total_amount' => 'required|numeric|min:0',
            'payment_method' => 'required|in:cash,transfer,credit_card',
            'status' => 'nullable|in:pending,paid,failed',
            'paid_at' => 'nullable|date',
        ]);

        if (!isset($validated['status'])) {
            $validated['status'] = 'paid';
        }

        if (!isset($validated['paid_at']) && $validated['status'] === 'paid') {
            $validated['paid_at'] = now();
        }

        $payment = Payment::create($validated);
        $payment->load(['guest', 'transactionDetails.room']);
        
        return response()->json($payment, 201);
    }

    /**
     * Display the specified resource.
     */
    public function show($id)
    {
        $payment = Payment::with(['guest', 'transactionDetails.room'])
            ->findOrFail($id);
        return response()->json($payment);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, $id)
    {
        $payment = Payment::findOrFail($id);

        $validated = $request->validate([
            'guest_id' => 'sometimes|required|exists:guests,id',
            'total_amount' => 'sometimes|required|numeric|min:0',
            'payment_method' => 'sometimes|required|in:cash,transfer,credit_card',
            'status' => 'sometimes|required|in:pending,paid,failed',
            'paid_at' => 'nullable|date',
        ]);

        $payment->update($validated);
        $payment->load(['guest', 'transactionDetails.room']);
        
        return response()->json($payment);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy($id)
    {
        $payment = Payment::findOrFail($id);
        $payment->delete();
        return response()->json(null, 204);
    }
}
