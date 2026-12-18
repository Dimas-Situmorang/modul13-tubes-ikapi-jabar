<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\PublisherRequest;
use App\Models\Publisher;
use Illuminate\Http\Request;

class PublisherController extends Controller
{
    public function index()
    {
        return response()->json(['data' => Publisher::with('books')->orderBy('nama')->get()->map(fn ($p) => $p->toPublicArray())]);
    }

    public function show(Publisher $publisher)
    {
        return response()->json(['data' => $publisher->load('books')->toPublicArray()]);
    }

    public function store(PublisherRequest $request)
    {
        if (Publisher::where('user_id', $request->user()->id)->exists()) {
            return response()->json(['message' => 'Akun ini sudah terhubung ke penerbit.'], 409);
        } $p = Publisher::create([...$request->validated(), 'user_id' => $request->user()->id]);

        return response()->json(['data' => $p->toPublicArray()], 201);
    }

    public function update(PublisherRequest $request, Publisher $publisher)
    {
        abort_unless($publisher->user_id === $request->user()->id, 403, 'Penerbit ini bukan milik Anda.');
        $publisher->update($request->validated());

        return response()->json(['data' => $publisher->fresh()->toPublicArray()]);
    }

    public function destroy(Request $request, Publisher $publisher)
    {
        abort_unless($publisher->user_id === $request->user()->id, 403, 'Penerbit ini bukan milik Anda.');
        if ($publisher->books()->exists()) {
            return response()->json(['message' => 'Hapus buku penerbit terlebih dahulu.'], 409);
        } $publisher->delete();

        return response()->json(['message' => 'Penerbit dihapus.']);
    }
}
