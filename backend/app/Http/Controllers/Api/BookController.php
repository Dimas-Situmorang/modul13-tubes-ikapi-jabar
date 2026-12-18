<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\StoreBookRequest;
use App\Http\Requests\Api\UpdateBookRequest;
use App\Models\Book;
use App\Models\Publisher;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class BookController extends Controller
{
    public function index(Request $request)
    {
        $q = Book::with('publisher')->orderBy('title');
        if ($request->filled('publisher_id')) {
            $q->where('publisher_id', $request->integer('publisher_id'));
        }

return response()->json(['data' => $q->get()->map(fn ($b) => $b->toPublicArray())]);
    }

    public function show(Book $book)
    {
        return response()->json(['data' => $book->load('publisher')->toPublicArray()]);
    }

    public function store(StoreBookRequest $request)
    {
        $publisher = Publisher::where('user_id', $request->user()->id)->firstOrFail();
        $data = $request->safe()->except(['cover']);
        $data['publisher_id'] = $publisher->id;
        if ($request->hasFile('cover')) {
            $data['cover_path'] = $request->file('cover')->store('private/ikapi-covers', 'local');
        } $book = Book::create($data);

        return response()->json(['data' => $book->load('publisher')->toPublicArray()], 201);
    }

    public function update(UpdateBookRequest $request, Book $book)
    {
        abort_unless($book->publisher?->user_id === $request->user()->id, 403, 'Buku ini bukan milik penerbit Anda.');
        $data = $request->safe()->except(['cover', 'remove_cover']);
        if ($request->boolean('remove_cover') && $book->cover_path) {
            Storage::disk('local')->delete($book->cover_path);
            $book->cover_path = null;
        } if ($request->hasFile('cover')) {
            if ($book->cover_path) {
                Storage::disk('local')->delete($book->cover_path);
            } $book->cover_path = $request->file('cover')->store('private/ikapi-covers', 'local');
        } $book->fill($data)->save();

        return response()->json(['data' => $book->fresh()->load('publisher')->toPublicArray()]);
    }

    public function destroy(Request $request, Book $book)
    {
        abort_unless($book->publisher?->user_id === $request->user()->id, 403, 'Buku ini bukan milik penerbit Anda.');
        if ($book->cover_path) {
            Storage::disk('local')->delete($book->cover_path);
        } $book->delete();

        return response()->json(['message' => 'Buku dihapus.']);
    }

    public function cover(Book $book)
    {
        abort_unless($book->cover_path && Storage::disk('local')->exists($book->cover_path), 404);

        return response()->file(Storage::disk('local')->path($book->cover_path));
    }
}
