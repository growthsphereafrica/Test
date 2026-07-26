<?php

namespace App\Enums;

enum LanguagePref: string
{
    case Twi = 'twi';
    case En = 'en';
    case Both = 'both';

    public function label(): string
    {
        return match ($this) {
            self::Twi => 'Twi',
            self::En => 'English',
            self::Both => 'Twi + English',
        };
    }
}
