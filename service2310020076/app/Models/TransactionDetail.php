<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use App\Models\Payment;
use App\Models\Room;

class TransactionDetail extends Model
{
    use HasFactory;

    protected $fillable = [
        'payment_id',
        'room_id',
        'check_in',
        'check_out',
        'nights',
        'room_total',
    ];


    protected $casts = [
        'check_in' => 'date',
        'check_out' => 'date',
        'nights' => 'integer',
        'room_total' => 'decimal:2',
    ];

    public function payment()
    {
        return $this->belongsTo(Payment::class);
    }

    public function room()
    {
        return $this->belongsTo(Room::class);
    }
}
