<?php

namespace App\Http\Requests\Profile;

use Illuminate\Foundation\Http\FormRequest;

class UpdateSoundRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'sound_enabled' => ['sometimes', 'boolean'],
            'speaker_gender' => ['sometimes', 'in:female,male'],
            'speech_rate' => ['sometimes', 'numeric', 'min:0.5', 'max:2.0'],
            'speech_pitch' => ['sometimes', 'numeric', 'min:0.5', 'max:2.0'],
        ];
    }

    public function messages(): array
    {
        return [
            'speaker_gender.in' => 'Speaker gender must be either female or male.',
            'speech_rate.min' => 'Speech rate must be at least 0.5.',
            'speech_rate.max' => 'Speech rate must not exceed 2.0.',
            'speech_pitch.min' => 'Speech pitch must be at least 0.5.',
            'speech_pitch.max' => 'Speech pitch must not exceed 2.0.',
        ];
    }
}
