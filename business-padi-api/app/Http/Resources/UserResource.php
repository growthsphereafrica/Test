<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class UserResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'phone' => $this->phone,
            'email' => $this->email,
            'name' => $this->name,
            'profile' => new ProfileResource($this->whenLoaded('profile')),
            'subscription' => new SubscriptionResource($this->whenLoaded('subscription')),
            'roles' => $this->roles->pluck('role.value'),
            'created_at' => $this->created_at?->toISOString(),
        ];
    }
}
