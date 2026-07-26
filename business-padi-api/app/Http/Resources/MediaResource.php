<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class MediaResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'name' => $this->name,
            'path' => $this->path,
            'mime_type' => $this->mime_type,
            'size' => $this->size,
            'kind' => $this->kind?->value,
            'created_at' => $this->created_at?->toISOString(),
        ];
    }
}
