<?php

namespace App\Http\Requests\Nlp;

use App\Http\Requests\BaseFormRequest;

class TranslateRequest extends BaseFormRequest
{
    public function rules(): array
    {
        return [
            'text' => ['required', 'string', 'max:5000'],
            'lang' => ['required', 'string', 'max:10'],
        ];
    }

    public function messages(): array
    {
        return [
            'text.required' => 'Text to translate is required',
            'lang.required' => 'Target language is required',
        ];
    }
}
