<?php

namespace App\Observers;

use App\Models\Transaction;
use Illuminate\Support\Facades\Log;

class TransactionObserver
{
    public function created(Transaction $transaction): void
    {
        Log::info('Transaction created', [
            'transaction_id' => $transaction->id,
            'user_id' => $transaction->user_id,
            'type' => $transaction->type->value,
            'amount' => $transaction->amount,
            'category' => $transaction->category?->value,
            'source' => $transaction->source?->value,
        ]);
    }
}
