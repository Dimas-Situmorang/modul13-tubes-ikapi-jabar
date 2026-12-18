<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class UpdateBookRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return ['title' => 'sometimes|required|string|max:200', 'author_name' => 'sometimes|required|string|max:160', 'description' => 'nullable|string|max:5000', 'price' => 'sometimes|required|integer|min:0|max:50000000', 'stock' => 'sometimes|required|integer|min:0|max:100000', 'cover' => 'nullable|image|mimes:jpg,jpeg,png|max:2048', 'remove_cover' => 'sometimes|boolean'];
    }
}
