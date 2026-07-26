<?php

namespace App\Services;

use App\Models\PensionContribution;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

class PensionService
{
    public const MONTHLY_AMOUNT = 500;

    public function ensureCurrentMonth(string $userId): PensionContribution
    {
        $monthYear = now()->format('Y-m');

        return PensionContribution::firstOrCreate(
            ['user_id' => $userId, 'month_year' => $monthYear],
            [
                'amount' => self::MONTHLY_AMOUNT,
            ]
        );
    }

    public function getSummary(string $userId): array
    {
        $contributions = PensionContribution::where('user_id', $userId)->get();

        return [
            'total_contributed' => (float) $contributions->sum('amount'),
            'month_count' => $contributions->count(),
            'monthly_amount' => self::MONTHLY_AMOUNT,
        ];
    }

    public function listContributions(string $userId): Collection
    {
        return PensionContribution::where('user_id', $userId)
            ->orderByDesc('month_year')
            ->get();
    }
}
