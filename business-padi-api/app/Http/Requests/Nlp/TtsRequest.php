<?php

namespace App\Http\Requests\Nlp;

use App\Http\Requests\BaseFormRequest;

class TtsRequest extends BaseFormRequest
{
    public function rules(): array
    {
        return [
            'text' => ['required', 'string', 'max:5000'],
            'language' => ['nullable', 'string', 'max:10'],
            'speaker_id' => ['nullable', 'string', 'max:50'],
        ];
    }

    public function messages(): array
    {
        return [
            'text.required' => 'Text is required for TTS',
        ];
    }
}
