<?php

namespace App\Http\Requests\Transaction;

use App\Enums\TransactionSource;
use App\Enums\TxCategory;
use App\Http\Requests\BaseFormRequest;

class BulkStoreTransactionRequest extends BaseFormRequest
{
    public function rules(): array
    {
        return [
            'transactions' => ['required', 'array', 'min:1', 'max:100'],
            'transactions.*.type' => ['required', 'string', 'in:sale,cost'],
            'transactions.*.amount' => ['required', 'numeric', 'min:0.01'],
            'transactions.*.description' => ['nullable', 'string', 'max:500'],
            'transactions.*.category' => ['nullable', 'string', 'in:' . implode(',', TxCategory::values())],
            'transactions.*.source' => ['nullable', 'string', 'in:' . implode(',', array_column(TransactionSource::cases(), 'value'))],
            'transactions.*.raw_text' => ['nullable', 'string', 'max:1000'],
            'transactions.*.created_at' => ['nullable', 'date'],
        ];
    }
}
