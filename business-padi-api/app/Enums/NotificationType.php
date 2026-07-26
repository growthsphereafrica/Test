<?php

namespace App\Enums;

enum NotificationType: string
{
    case Info = 'info';
    case Warning = 'warning';
    case Payment = 'payment';
    case Reminder = 'reminder';

    public function label(): string
    {
        return match ($this) {
            self::Info => 'Info / Nsɛm',
            self::Warning => 'Warning / Kɔkɔ',
            self::Payment => 'Payment / Sika',
            self::Reminder => 'Reminder / Nkae',
        };
    }
}
