<?php

namespace App\Http\Requests\Auth;

use App\Http\Requests\BaseFormRequest;

class PhoneSigninRequest extends BaseFormRequest
{
    public function rules(): array
    {
        return [
            'phone' => ['required', 'string', 'max:20'],
            'password' => ['required', 'string'],
        ];
    }

    public function messages(): array
    {
        return [
            'phone.required' => 'Phone number is required',
            'password.required' => 'Password is required',
        ];
    }
}
