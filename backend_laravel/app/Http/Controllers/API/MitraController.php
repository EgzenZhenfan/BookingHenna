<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Mitra;

class MitraController extends Controller
{
    public function index()
    {
        $mitras = Mitra::withCount(['user' => function($q) {}]) // just to join if needed, but we need produk count
            ->withCount(['user']) // just dummy
            ->get();
            
        // Let's do raw or simple eloquent for jumlah_produk
        $mitras = Mitra::withCount(['produk' => function ($query) {
            $query->where('status', 'Aktif');
        }])->get();

        // format response to match nodejs structure
        $result = $mitras->map(function($m) {
            return [
                'id_mitra' => $m->id,
                'id_user' => $m->user_id,
                'nama_usaha' => $m->nama_usaha,
                'alamat' => $m->alamat,
                'kota' => $m->kota,
                'deskripsi' => $m->deskripsi,
                'foto_profil' => $m->foto_profil,
                'jam_operasional' => $m->jam_operasional,
                'jumlah_produk' => $m->produk_count
            ];
        });

        return response()->json($result);
    }

    public function show($id)
    {
        $mitra = Mitra::find($id);
        if (!$mitra) return response()->json(['message' => 'Mitra not found'], 404);
        
        $mitra->load('user');
        
        // map id_mitra
        $mitra->id_mitra = $mitra->id;
        
        // Calculate realtime stats
        $produkIds = \App\Models\Produk::where('mitra_id', $mitra->id)->pluck('id');
        $bookings = \App\Models\Booking::whereIn('produk_id', $produkIds)
            ->whereIn('status', ['Selesai', 'Disetujui', 'Diterima'])
            ->with('produk')
            ->get();
            
        $mitra->pesanan_disetujui = $bookings->count();
        $mitra->estimasi_pendapatan = $bookings->sum(function($b) {
            return $b->produk->harga;
        });
        
        return response()->json($mitra);
    }

    public function update(Request $request)
    {
        $mitra = Mitra::where('user_id', $request->user()->id)->first();
        if (!$mitra) return response()->json(['message' => 'Mitra not found'], 404);

        $updateData = $request->only([
            'nama_usaha', 'alamat', 'kota', 'deskripsi', 'jam_operasional'
        ]);

        if ($request->hasFile('foto_profil')) {
            $updateData['foto_profil'] = $request->file('foto_profil')->store('mitra', 'public');
        }

        $mitra->update($updateData);

        if ($request->has('nama_pemilik')) {
            $request->user()->update(['name' => $request->nama_pemilik]);
        }
        
        if ($request->has('no_hp')) {
            $request->user()->update(['no_hp' => $request->no_hp]);
        }

        if ($request->has('email') && $request->email !== $request->user()->email) {
            $request->validate(['email' => 'email|unique:users,email']);
            $request->user()->update(['email' => $request->email]);
        }

        return response()->json(['message' => 'Profil mitra berhasil diperbarui']);
    }
}
