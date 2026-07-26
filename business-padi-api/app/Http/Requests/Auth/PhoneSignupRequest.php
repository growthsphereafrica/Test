<?php

namespace App\Http\Requests\Auth;

use App\Http\Requests\BaseFormRequest;

class PhoneSignupRequest extends BaseFormRequest
{
    public function rules(): array
    {
        return [
            'phone' => ['required', 'string', 'max:20', 'unique:users,phone'],
            'referral_code' => ['nullable', 'string', 'max:20'],
        ];
    }

    public function messages(): array
    {
        return [
            'phone.required' => 'Phone number is required',
            'phone.unique' => 'This phone number is already registered',
        ];
    }
}
