<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Room;
use Illuminate\Http\Request;

class RoomController extends Controller
{
    public function index()
    {
        $rooms = Room::all();
        return response()->json($rooms);
    }

    public function show($id)
    {
        $room = Room::find($id);
        if (!$room) {
            return response()->json(['message' => 'Room not found'], 404);
        }
        return response()->json($room);
    }
    public function store(Request $request)
    {
        $validated = $request->validate([
            'room_number' => 'required|string',
            'room_type' => 'required|string|in:Standard,Deluxe,Suite',
            'status' => 'required|string|in:available,occupied,dirty',
            'price_per_night' => 'required|numeric',
        ]);

        $room = Room::create($validated);
        return response()->json($room, 201);
    }
    public function update(Request $request, $id)
    {
        $room = Room::find($id);
        if (!$room) {
            return response()->json(['message' => 'Room not found'], 404);
        }

        $validated = $request->validate([
            'room_number' => 'required|string',
            'room_type' => 'required|string|in:Standard,Deluxe,Suite',
            'price_per_night' => 'required|numeric',
            'status' => 'required|string|in:available,occupied,dirty',
        ]);

        $room->update($validated);
        return response()->json($room);
    }

    public function destroy($id)
    {
        $room = Room::find($id);
        if (!$room) {
            return response()->json(['message' => 'Room not found'], 404);
        }

        $room->delete();
        return response()->json(['message' => 'Room deleted successfully'], 200);
    }
}