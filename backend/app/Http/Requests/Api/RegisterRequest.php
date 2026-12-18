<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class RegisterRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return ['name' => 'required|string|max:120', 'email' => 'required|email|max:190|unique:users,email', 'password' => 'required|string|min:8|confirmed', 'device_name' => 'nullable|string|max:100'];
    }
}
