<?php

namespace App\Enums;

enum SubscriptionPlan: string
{
    case Free = 'free';
    case Paid = 'paid';

    public function label(): string
    {
        return match ($this) {
            self::Free => 'Free / Kwa',
            self::Paid => 'Paid / Wɔatua Ka',
        };
    }
}
