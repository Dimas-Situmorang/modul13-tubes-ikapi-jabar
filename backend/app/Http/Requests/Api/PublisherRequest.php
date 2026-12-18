<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class PublisherRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return ['nama' => 'required|string|max:160', 'kota' => 'required|string|max:100', 'deskripsi' => 'nullable|string|max:2000'];
    }
}
