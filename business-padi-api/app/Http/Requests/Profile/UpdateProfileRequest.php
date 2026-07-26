<?php

namespace App\Http\Requests\Profile;

use Illuminate\Foundation\Http\FormRequest;

class UpdateProfileRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'phone' => ['sometimes', 'nullable', 'string', 'max:20', 'regex:/^[+0-9\s-]+$/'],
            'momo' => ['sometimes', 'nullable', 'string', 'max:20', 'regex:/^[+0-9\s-]+$/'],
            'referral_code' => ['sometimes', 'nullable', 'string', 'max:20'],
            'language_pref' => ['sometimes', 'string', 'in:twi,en,both'],
        ];
    }

    public function messages(): array
    {
        return [
            'phone.regex' => 'Phone number may only contain digits, plus signs, spaces, and hyphens.',
            'momo.regex' => 'MoMo number may only contain digits, plus signs, spaces, and hyphens.',
        ];
    }
}
