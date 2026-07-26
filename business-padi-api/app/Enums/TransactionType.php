<?php

namespace App\Enums;

enum TransactionType: string
{
    case Sale = 'sale';
    case Cost = 'cost';

    public function label(): string
    {
        return match ($this) {
            self::Sale => 'Sale / Tɔn',
            self::Cost => 'Cost / Ka',
        };
    }
}
