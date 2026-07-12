<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Produk extends Model
{
    use HasFactory;
    
    protected $fillable = ['mitra_id', 'kategori_id', 'nama_produk', 'harga', 'deskripsi', 'foto', 'status'];

    public function mitra() {
        return $this->belongsTo(Mitra::class);
    }
    
    public function kategori() {
        return $this->belongsTo(Kategori::class);
    }
}
