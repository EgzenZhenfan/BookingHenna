<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Booking;
use App\Models\Mitra;

class BookingController extends Controller
{
    public function store(Request $request)
    {
        $request->validate([
            'id_produk' => 'required',
            'tanggal' => 'required|date',
            'jam' => 'required',
            'alamat' => 'required'
        ]);

        $booking = Booking::create([
            'produk_id' => $request->id_produk,
            'user_id' => $request->user()->id,
            'tanggal' => $request->tanggal,
            'jam' => $request->jam,
            'alamat' => $request->alamat,
            'catatan' => $request->catatan,
            'status' => 'Pending'
        ]);

        return response()->json([
            'message' => 'Booking created successfully',
            'id_booking' => $booking->id
        ], 201);
    }

    public function getByUser(Request $request)
    {
        $bookings = Booking::with(['produk.mitra'])
            ->where('user_id', $request->user()->id)
            ->orderBy('created_at', 'desc')
            ->get();
            
        $result = $bookings->map(function($b) {
            return [
                'id_booking' => $b->id,
                'id_produk' => $b->produk_id,
                'tanggal' => $b->tanggal,
                'jam' => $b->jam,
                'alamat' => $b->alamat,
                'catatan' => $b->catatan,
                'status' => $b->status,
                'nama_produk' => $b->produk->nama_produk ?? '',
                'foto_produk' => $b->produk->foto ?? '',
                'nama_usaha' => $b->produk->mitra->nama_usaha ?? ''
            ];
        });

        return response()->json($result);
    }

    public function getByMitra(Request $request)
    {
        $mitra = Mitra::where('user_id', $request->user()->id)->first();
        if (!$mitra) return response()->json(['message' => 'You are not a valid mitra'], 403);

        $bookings = Booking::with(['produk', 'user'])
            ->whereHas('produk', function($q) use ($mitra) {
                $q->where('mitra_id', $mitra->id);
            })
            ->orderBy('created_at', 'desc')
            ->get();
            
        $result = $bookings->map(function($b) {
            return [
                'id_booking' => $b->id,
                'id_produk' => $b->produk_id,
                'tanggal' => $b->tanggal,
                'jam' => $b->jam,
                'alamat' => $b->alamat,
                'catatan' => $b->catatan,
                'status' => $b->status,
                'nama_produk' => $b->produk->nama_produk ?? '',
                'nama_user' => $b->user->name ?? '',
                'no_hp' => $b->user->no_hp ?? ''
            ];
        });

        return response()->json($result);
    }

    public function updateStatus(Request $request, $id)
    {
        $booking = Booking::find($id);
        if (!$booking) return response()->json(['message' => 'Not found'], 404);

        $booking->update(['status' => $request->status]);
        
        return response()->json(['message' => 'Booking status updated to ' . $request->status]);
    }
}
