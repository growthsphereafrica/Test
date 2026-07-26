<?php

namespace App\Http\Resources;

use Illuminate\Http\Resources\Json\JsonResource;

class UserRoleResource extends JsonResource
{
    public function toArray($request): array
    {
        return [
            'id' => $this->id,
            'role' => $this->role,
            'assigned_by' => $this->assigned_by,
            'created_at' => $this->created_at?->toISOString(),
        ];
    }
}
