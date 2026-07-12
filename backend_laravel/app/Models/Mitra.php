<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Mitra extends Model
{
    use HasFactory;
    
    protected $fillable = ['user_id', 'nama_usaha', 'alamat', 'kota', 'deskripsi', 'foto_profil', 'jam_operasional'];

    public function user() {
        return $this->belongsTo(User::class);
    }
    
    public function produk() {
        return $this->hasMany(Produk::class, 'mitra_id');
    }
}
