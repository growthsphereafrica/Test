<?php

namespace App\Http\Requests\Transaction;

use App\Enums\TransactionSource;
use App\Enums\TransactionType;
use App\Enums\TxCategory;
use App\Http\Requests\BaseFormRequest;

class StoreTransactionRequest extends BaseFormRequest
{
    public function rules(): array
    {
        return [
            'type' => ['required', 'string', 'in:sale,cost'],
            'amount' => ['required', 'numeric', 'min:0.01'],
            'description' => ['nullable', 'string', 'max:500'],
            'category' => ['nullable', 'string', 'in:' . implode(',', TxCategory::values())],
            'source' => ['nullable', 'string', 'in:' . implode(',', array_column(TransactionSource::cases(), 'value'))],
            'raw_text' => ['nullable', 'string', 'max:1000'],
            'created_at' => ['nullable', 'date'],
        ];
    }

    public function messages(): array
    {
        return [
            'type.required' => 'Transaction type is required',
            'type.in' => 'Transaction type must be either sale or cost',
            'amount.required' => 'Amount is required',
            'amount.min' => 'Amount must be greater than zero',
        ];
    }
}
