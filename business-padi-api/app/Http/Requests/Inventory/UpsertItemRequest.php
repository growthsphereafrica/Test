<?php

namespace App\Http\Requests\Inventory;

use App\Http\Requests\BaseFormRequest;

class UpsertItemRequest extends BaseFormRequest
{
    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:255'],
            'unit' => ['sometimes', 'string', 'max:50'],
            'cost_per_unit' => ['nullable', 'numeric', 'min:0'],
        ];
    }

    public function messages(): array
    {
        return [
            'name.required' => 'Item name is required',
        ];
    }
}
