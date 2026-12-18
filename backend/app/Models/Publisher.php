<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Publisher extends Model
{
    protected $fillable = ['user_id', 'nama', 'kota', 'deskripsi', 'logo_path'];

    protected $hidden = ['logo_path'];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function books(): HasMany
    {
        return $this->hasMany(Book::class);
    }

    public function toPublicArray(): array
    {
        return ['id' => $this->id, 'nama' => $this->nama, 'kota' => $this->kota, 'deskripsi' => $this->deskripsi, 'jumlah_buku' => $this->books()->count()];
    }
}
