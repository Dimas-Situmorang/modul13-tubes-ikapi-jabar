<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Book extends Model
{
    protected $fillable = ['publisher_id', 'title', 'author_name', 'description', 'price', 'stock', 'cover_path'];

    protected $hidden = ['cover_path'];

    protected function casts(): array
    {
        return ['price' => 'integer', 'stock' => 'integer'];
    }

    public function publisher(): BelongsTo
    {
        return $this->belongsTo(Publisher::class);
    }

    public function toPublicArray(): array
    {
        return ['id' => $this->id, 'publisher_id' => $this->publisher_id, 'title' => $this->title, 'author_name' => $this->author_name, 'description' => $this->description, 'price' => $this->price, 'stock' => $this->stock, 'cover_url' => $this->cover_path ? url('/api/books/'.$this->id.'/cover') : null, 'publisher' => $this->publisher?->only(['id', 'nama', 'kota'])];
    }
}
