<?php

namespace App\Enums;

enum TransactionSource: string
{
    case Voice = 'voice';
    case Manual = 'manual';

    public function label(): string
    {
        return match ($this) {
            self::Voice => 'Voice / Nne',
            self::Manual => 'Manual / Nsa',
        };
    }
}
