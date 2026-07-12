<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Booking extends Model
{
    use HasFactory;

    protected $fillable = ['produk_id', 'user_id', 'tanggal', 'jam', 'alamat', 'catatan', 'status'];

    public function produk() {
        return $this->belongsTo(Produk::class);
    }

    public function user() {
        return $this->belongsTo(User::class);
    }
}
