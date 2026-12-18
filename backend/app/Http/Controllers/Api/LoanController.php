<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\StoreLoanRequest;
use App\Http\Requests\Api\UpdateLoanRequest;
use App\Models\Book;
use App\Models\Loan;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class LoanController extends Controller
{
    public function index(Request $request)
    {
        $loans = Loan::with('book')->where('user_id', $request->user()->id)->latest()->get();

        return response()->json(['data' => $loans->map(fn ($l) => $l->toPublicArray())]);
    }

    public function store(StoreLoanRequest $request)
    {
        $loan = DB::transaction(function () use ($request) {
            $book = Book::whereKey($request->integer('book_id'))->lockForUpdate()->firstOrFail();
            if ($book->stok < 1) {
                abort(409, 'Stok buku tidak tersedia.');
            }
            $book->decrement('stok');

            return Loan::create(['book_id' => $book->id, 'user_id' => $request->user()->id, 'tanggal_pinjam' => now()->toDateString(), 'status' => 'Dipinjam']);
        });

        return response()->json(['data' => $loan->load('book')->toPublicArray()], 201);
    }

    public function update(UpdateLoanRequest $request, Loan $loan)
    {
        abort_unless($loan->user_id === $request->user()->id, 403, 'Peminjaman ini bukan milik Anda.');
        if ($loan->status === 'Dikembalikan' && $request->validated('status') === 'Dipinjam') {
            return response()->json(['message' => 'Status peminjaman yang sudah selesai tidak dapat diaktifkan kembali.'], 409);
        }
        if ($loan->status !== 'Dikembalikan' && $request->validated('status') === 'Dikembalikan') {
            DB::transaction(function () use ($loan) {
                $loan->update(['status' => 'Dikembalikan', 'tanggal_kembali' => now()->toDateString()]);
                $loan->book()->increment('stok');
            });
        }

        return response()->json(['data' => $loan->fresh()->load('book')->toPublicArray()]);
    }

    public function destroy(Request $request, Loan $loan)
    {
        abort_unless($loan->user_id === $request->user()->id, 403, 'Peminjaman ini bukan milik Anda.');
        DB::transaction(function () use ($loan) {
            if ($loan->status === 'Dipinjam') {
                $loan->book()->increment('stok');
            } $loan->delete();
        });

        return response()->json(['message' => 'Peminjaman dihapus.']);
    }
}
