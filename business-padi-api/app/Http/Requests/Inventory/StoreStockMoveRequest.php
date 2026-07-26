<?php

namespace App\Http\Requests\Inventory;

use App\Http\Requests\BaseFormRequest;

class StoreStockMoveRequest extends BaseFormRequest
{
    public function rules(): array
    {
        return [
            'item_id' => ['required', 'uuid', 'exists:inventory_items,id'],
            'qty_delta' => ['required', 'numeric'],
        ];
    }

    public function messages(): array
    {
        return [
            'item_id.required' => 'Item ID is required',
            'item_id.exists' => 'The selected item does not exist',
            'qty_delta.required' => 'Quantity delta is required',
        ];
    }
}
