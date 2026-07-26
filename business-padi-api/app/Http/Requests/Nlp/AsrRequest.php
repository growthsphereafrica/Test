<?php

namespace App\Http\Requests\Nlp;

use Illuminate\Foundation\Http\FormRequest;

class AsrRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'language' => ['sometimes', 'string'],
        ];
    }
}
