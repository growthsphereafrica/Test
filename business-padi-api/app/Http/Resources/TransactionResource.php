<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class TransactionResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'type' => $this->type?->value,
            'amount' => $this->amount,
            'description' => $this->description,
            'category' => $this->category?->value,
            'source' => $this->source?->value,
            'raw_text' => $this->raw_text,
            'created_at' => $this->created_at?->toISOString(),
        ];
    }
}
