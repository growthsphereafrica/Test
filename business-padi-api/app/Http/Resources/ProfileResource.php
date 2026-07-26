<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ProfileResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'phone' => $this->phone,
            'momo' => $this->momo,
            'referral_code' => $this->referral_code,
            'user_code' => $this->user_code,
            'language_pref' => $this->language_pref?->value,
            'sound_enabled' => $this->sound_enabled,
            'speaker_gender' => $this->speaker_gender?->value,
            'speech_rate' => $this->speech_rate,
            'speech_pitch' => $this->speech_pitch,
            'avatar_url' => $this->avatar_url,
            'created_at' => $this->created_at?->toISOString(),
            'updated_at' => $this->updated_at?->toISOString(),
        ];
    }
}
