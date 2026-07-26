<?php

namespace App\Http\Resources;

use Illuminate\Http\Resources\Json\JsonResource;

class UserResource extends JsonResource
{
    public function toArray($request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'email' => $this->email,
            'phone' => $this->phone,
            'role' => $this->role,
            'subscription_plan' => $this->subscription_plan,
            'subscription_expires_at' => $this->subscription_expires_at?->toISOString(),
            'is_active' => $this->is_active,
            'language_preference' => $this->language_preference,
            'profile' => new ProfileResource($this->whenLoaded('profile')),
            'roles' => UserRoleResource::collection($this->whenLoaded('roles')),
            'created_at' => $this->created_at?->toISOString(),
        ];
    }
}
