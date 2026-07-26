<?php

namespace App\Enums;

enum TxCategory: string
{
    case Food = 'food';
    case Logistics = 'logistics';
    case Rent = 'rent';
    case Utilities = 'utilities';
    case Inventory = 'inventory';
    case Other = 'other';

    public function label(): string
    {
        return match ($this) {
            self::Food => 'Food / Aduane',
            self::Logistics => 'Logistics / Akwantu',
            self::Rent => 'Rent / Agyaadeɛ',
            self::Utilities => 'Utilities / Nneɛma',
            self::Inventory => 'Inventory / Agyapadeɛ',
            self::Other => 'Other / Foforɔ',
        };
    }

    public static function values(): array
    {
        return array_column(self::cases(), 'value');
    }
}
