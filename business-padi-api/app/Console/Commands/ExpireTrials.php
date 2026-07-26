<?php

namespace App\Console\Commands;

use App\Enums\SubscriptionPlan;
use App\Models\Subscription;
use App\Services\NotificationService;
use Illuminate\Console\Command;

class ExpireTrials extends Command
{
    protected $signature = 'subscriptions:expire-trials';
    protected $description = 'Notify users whose 3-month free trial has expired';

    public function handle(NotificationService $notificationService): int
    {
        $now = now();
        $expiredTrials = Subscription::with('user')
            ->where('plan', SubscriptionPlan::Free)
            ->where('trial_started_at', '<=', $now->copy()->subMonths(3))
            ->get();

        $notified = 0;

        foreach ($expiredTrials as $sub) {
            $daysSinceExpired = (int) $now->diffInDays(
                $sub->trial_started_at->copy()->addMonths(3)
            );

            // Only notify on day 1, 7, 14, 30 after expiry
            if (in_array($daysSinceExpired, [1, 7, 14, 30])) {
                $notificationService->createForUser(
                    $sub->user_id,
                    'Wo trial awie! / Trial expired!',
                    "Wo free trial awie nna {$daysSinceExpired}. Tua ka na kɔ so. / Your free trial ended {$daysSinceExpired} day" . ($daysSinceExpired === 1 ? '' : 's') . " ago. Subscribe to continue.",
                    'payment'
                );
                $notified++;
            }
        }

        $this->info("Notified {$notified} users with expired trials at {$now->toDateTimeString()}");
        return self::SUCCESS;
    }
}
