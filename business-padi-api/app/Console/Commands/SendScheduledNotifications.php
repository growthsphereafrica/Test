<?php

namespace App\Console\Commands;

use App\Services\NotificationService;
use App\Models\Subscription;
use App\Enums\SubscriptionPlan;
use Illuminate\Console\Command;

class SendScheduledNotifications extends Command
{
    protected $signature = 'notifications:send';
    protected $description = 'Send scheduled notifications based on time of day and user state';

    public function handle(NotificationService $notificationService): int
    {
        $now = now();
        $currentHour = $now->hour;
        $subscriptions = Subscription::with('user')->get();

        $sent = 0;

        foreach ($subscriptions as $sub) {
            $userId = $sub->user_id;
            $isPaid = $sub->plan === SubscriptionPlan::Paid;
            $trialStart = $sub->trial_started_at;
            $trialEnd = $trialStart->copy()->addMonths(3);
            $daysToTrialEnd = max(0, (int) $now->diffInDays($trialEnd, false));
            $monthsSinceStart = $now->diffInDays($trialStart) / 30.44;

            // 9 AM: Morning reminder
            if ($currentHour === 9) {
                $notificationService->createForUser(
                    $userId,
                    'Twerɛ wo ka ne wo tɔn / Record Costs & Sales',
                    'Ɛyɛ anɔpa! Twerɛ wo ka ne nneɛma a wotɔn nnɛ. / Good morning! Record your costs and sales today.',
                    'reminder'
                );
                $sent++;
            }

            // 5 PM: Evening reminder
            if ($currentHour === 17) {
                $notificationService->createForUser(
                    $userId,
                    'Twerɛ wo transaction / Record Transactions',
                    'Ɛyɛ anwummerɛ! Twerɛ wo transaction a ɛka nnɛ ho. / Good evening! Record today\'s remaining transactions.',
                    'reminder'
                );
                $sent++;
            }

            // Trial phase notifications
            if (!$isPaid) {
                // Weekly notices during month 2-3
                if ($monthsSinceStart >= 2 && $monthsSinceStart < 3 && $now->dayOfWeek === 1 && $currentHour === 9) {
                    $notificationService->createForUser(
                        $userId,
                        'Wo trial bɛwie! / Trial ending soon!',
                        "Nna {$daysToTrialEnd} nkutoo ka wo trial. Tua ka na kɔ so. / {$daysToTrialEnd} days left in your free trial. Subscribe to continue.",
                        'warning'
                    );
                    $sent++;
                }

                // 30 days before trial end
                if ($daysToTrialEnd === 30 && $currentHour === 9) {
                    $notificationService->createForUser(
                        $userId,
                        'Bosome 1 ka! / 1 month left!',
                        'Wo trial bɛwie bosome 1 mu. Tua ka seesei. / Your trial ends in 1 month. Subscribe now.',
                        'payment'
                    );
                    $sent++;
                }
            }

            // Payment reminders for paid users
            if ($isPaid) {
                $endOfMonth = $now->copy()->endOfMonth();
                $daysToEndOfMonth = max(0, (int) $now->diffInDays($endOfMonth, false));

                if (in_array($daysToEndOfMonth, [7, 3, 1]) && $currentHour === 9) {
                    $price = $sub->billing_cycle === 'yearly'
                        ? 'GHS 2,000/afe'
                        : 'GHS 200/bosome';

                    $notificationService->createForUser(
                        $userId,
                        "Nna {$daysToEndOfMonth} ka payment! / {$daysToEndOfMonth} day" . ($daysToEndOfMonth === 1 ? '' : 's') . " to payment!",
                        "Wo payment ({$price}) bɛba nna {$daysToEndOfMonth} mu. / Your payment of {$price} is due in {$daysToEndOfMonth} day" . ($daysToEndOfMonth === 1 ? '' : 's') . ".",
                        'payment'
                    );
                    $sent++;
                }
            }
        }

        $this->info("Sent {$sent} notifications at {$now->toDateTimeString()}");
        return self::SUCCESS;
    }
}
