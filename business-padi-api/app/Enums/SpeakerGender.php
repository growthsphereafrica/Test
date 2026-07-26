<?php

namespace App\Enums;

enum SpeakerGender: string
{
    case Female = 'female';
    case Male = 'male';

    public function label(): string
    {
        return match ($this) {
            self::Female => 'Female / Baa',
            self::Male => 'Male / Kunu',
        };
    }
}
