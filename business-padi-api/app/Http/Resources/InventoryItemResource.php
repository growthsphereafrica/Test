<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class InventoryItemResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'name' => $this->name,
            'unit' => $this->unit,
            'cost_per_unit' => $this->cost_per_unit,
            'current_stock' => $this->currentStock(),
            'stock_value' => round($this->currentStock() * (float) ($this->cost_per_unit ?? 0), 2),
            'created_at' => $this->created_at?->toISOString(),
        ];
    }
}
