<?php

namespace App\Http\Resources;

use Illuminate\Http\Resources\Json\JsonResource;

class ProfileResource extends JsonResource
{
    public function toArray($request): array
    {
        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'business_name' => $this->business_name,
            'business_type' => $this->business_type,
            'location' => $this->location,
            'phone_secondary' => $this->phone_secondary,
            'avatar_url' => $this->avatar_url,
            'date_of_birth' => $this->date_of_birth?->toISOString(),
            'gender' => $this->gender,
            'created_at' => $this->created_at?->toISOString(),
        ];
    }
}
