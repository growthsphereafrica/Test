<?php

namespace App\Http\Requests\Admin;

use App\Http\Requests\BaseFormRequest;

class ExportTransactionsRequest extends BaseFormRequest
{
    public function rules(): array
    {
        return [
            'from' => ['nullable', 'date'],
            'to' => ['nullable', 'date', 'after_or_equal:from'],
            'type' => ['nullable', 'string', 'in:sale,cost'],
            'format' => ['nullable', 'string', 'in:csv,excel'],
        ];
    }
}
