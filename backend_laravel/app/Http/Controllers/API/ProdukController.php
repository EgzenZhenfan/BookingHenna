<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use App\Models\Produk;
use App\Models\Mitra;

class ProdukController extends Controller
{
    public function getAll()
    {
        $produks = Produk::with(['kategori', 'mitra.user'])
            ->where('status', 'Aktif')
            ->get();
            
        Log::info("API /produk/all dipanggil. Jumlah data aktif: " . $produks->count());
            
        $result = $produks->map(function($p) {
            return [
                'id_produk' => $p->id,
                'id_mitra' => $p->mitra_id,
                'id_kategori' => $p->kategori_id,
                'nama_produk' => $p->nama_produk,
                'harga' => $p->harga,
                'deskripsi' => $p->deskripsi,
                'foto' => $p->foto,
                'status' => $p->status,
                'nama_kategori' => $p->kategori->nama_kategori ?? '',
                'nama_usaha' => $p->mitra->nama_usaha ?? 'Mitra Henna',
                'alamat_mitra' => $p->mitra->alamat ?? 'Belum ada alamat',
                'no_hp_mitra' => $p->mitra->user->no_hp ?? ''
            ];
        });
        
        return response()->json($result);
    }

    public function getByMitra($mitra_id)
    {
        $produks = Produk::with('kategori')
            ->where('mitra_id', $mitra_id)
            ->where('status', 'Aktif')
            ->get();
            
        // Map to match the Node.js structure expectation if needed
        $result = $produks->map(function($p) {
            return [
                'id_produk' => $p->id,
                'id_mitra' => $p->mitra_id,
                'id_kategori' => $p->kategori_id,
                'nama_produk' => $p->nama_produk,
                'harga' => $p->harga,
                'deskripsi' => $p->deskripsi,
                'foto' => $p->foto,
                'status' => $p->status,
                'nama_kategori' => $p->kategori->nama_kategori ?? ''
            ];
        });
        
        return response()->json($result);
    }

    public function show($id)
    {
        $produk = Produk::with(['kategori', 'mitra'])->find($id);
        if (!$produk) return response()->json(['message' => 'Produk not found'], 404);
        
        return response()->json([
            'id_produk' => $produk->id,
            'id_mitra' => $produk->mitra_id,
            'id_kategori' => $produk->kategori_id,
            'nama_produk' => $produk->nama_produk,
            'harga' => $produk->harga,
            'deskripsi' => $produk->deskripsi,
            'foto' => $produk->foto,
            'status' => $produk->status,
            'nama_kategori' => $produk->kategori->nama_kategori ?? '',
            'nama_usaha' => $produk->mitra->nama_usaha ?? ''
        ]);
    }

    public function store(Request $request)
    {
        $mitra = Mitra::where('user_id', $request->user()->id)->first();
        if (!$mitra) return response()->json(['message' => 'You are not a valid mitra'], 403);
        
        $request->validate([
            'id_kategori' => 'required',
            'nama_produk' => 'required|string',
            'harga' => 'required|numeric',
            'foto' => 'nullable|image|max:10240'
        ]);

        $pathFoto = $request->foto;
        if ($request->hasFile('foto')) {
            $pathFoto = $request->file('foto')->store('produk', 'public');
        }

        $produk = Produk::create([
            'mitra_id' => $mitra->id,
            'kategori_id' => $request->id_kategori,
            'nama_produk' => $request->nama_produk,
            'harga' => $request->harga,
            'deskripsi' => $request->deskripsi,
            'foto' => $pathFoto,
            'status' => 'Aktif'
        ]);

        return response()->json([
            'message' => 'Produk added successfully', 
            'id_produk' => $produk->id
        ], 201);
    }

    public function update(Request $request, $id)
    {
        $produk = Produk::find($id);
        if (!$produk) return response()->json(['message' => 'Not found'], 404);

        $pathFoto = $produk->foto;
        if ($request->hasFile('foto')) {
            $pathFoto = $request->file('foto')->store('produk', 'public');
        }

        $produk->update([
            'kategori_id' => $request->id_kategori ?? $produk->kategori_id,
            'nama_produk' => $request->nama_produk ?? $produk->nama_produk,
            'harga' => $request->harga ?? $produk->harga,
            'deskripsi' => $request->deskripsi ?? $produk->deskripsi,
            'foto' => $pathFoto,
            'status' => $request->status ?? $produk->status
        ]);

        return response()->json(['message' => 'Produk updated successfully']);
    }

    public function destroy($id)
    {
        $produk = Produk::find($id);
        if ($produk) {
            $produk->update(['status' => 'Nonaktif']);
        }
        return response()->json(['message' => 'Produk deactivated successfully']);
    }
}
