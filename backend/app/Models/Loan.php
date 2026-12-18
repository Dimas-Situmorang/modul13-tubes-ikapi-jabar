<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Loan extends Model
{
    protected $fillable = ['book_id', 'user_id', 'tanggal_pinjam', 'tanggal_kembali', 'status'];

    protected function casts(): array
    {
        return ['tanggal_pinjam' => 'date:Y-m-d', 'tanggal_kembali' => 'date:Y-m-d'];
    }

    public function book(): BelongsTo
    {
        return $this->belongsTo(Book::class);
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function toPublicArray(): array
    {
        return ['id' => $this->id, 'book_id' => $this->book_id, 'user_id' => $this->user_id,
            'tanggal_pinjam' => $this->tanggal_pinjam?->format('Y-m-d'),
            'tanggal_kembali' => $this->tanggal_kembali?->format('Y-m-d'), 'status' => $this->status,
            'book' => $this->book?->toPublicArray()];
    }
}
