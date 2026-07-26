<?php

namespace App\Console\Commands;

use App\Models\Subscription;
use App\Enums\SubscriptionPlan;
use App\Models\PensionContribution;
use Illuminate\Console\Command;

class AccumulatePensionContributions extends Command
{
    protected $signature = 'pension:accumulate';
    protected $description = 'Auto-accumulate pension contributions for paid users';

    public function handle(): int
    {
        $monthYear = now()->format('Y-m');
        $paidUsers = Subscription::where('plan', SubscriptionPlan::Paid)
            ->pluck('user_id');

        $created = 0;

        foreach ($paidUsers as $userId) {
            $existing = PensionContribution::where('user_id', $userId)
                ->where('month_year', $monthYear)
                ->first();

            if (!$existing) {
                PensionContribution::create([
                    'user_id' => $userId,
                    'amount' => 500.00,
                    'month_year' => $monthYear,
                ]);
                $created++;
            }
        }

        $this->info("Created {$created} pension contributions for {$monthYear}");
        return self::SUCCESS;
    }
}
