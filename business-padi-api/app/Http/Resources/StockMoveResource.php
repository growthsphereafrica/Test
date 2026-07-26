<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class StockMoveResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'item_id' => $this->item_id,
            'item' => new InventoryItemResource($this->whenLoaded('item')),
            'qty_delta' => $this->qty_delta,
            'created_at' => $this->created_at?->toISOString(),
        ];
    }
}
