<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Subscription;
use App\Enums\SubscriptionPlan;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class PaystackWebhookController extends Controller
{
    use ApiResponse;

    public function handle(Request $request): JsonResponse
    {
        try {
            $payload = $request->all();
            $signature = $request->header('X-Paystack-Signature');

            // Verify webhook signature
            $webhookSecret = config('payment.webhook_secret');
            if ($webhookSecret) {
                $computed = hash_hmac('sha512', json_encode($payload), $webhookSecret);
                if (!hash_equals($computed, $signature ?? '')) {
                    Log::warning('Paystack webhook signature mismatch');
                    return $this->error('Invalid signature', 400);
                }
            }

            $event = $payload['event'] ?? '';

            if ($event === 'charge.success') {
                $data = $payload['data'] ?? [];
                $reference = $data['reference'] ?? '';
                $metadata = $data['metadata'] ?? [];
                $userId = $metadata['user_id'] ?? null;

                if (!$userId || !$reference) {
                    return $this->error('Missing user_id or reference', 400);
                }

                // Idempotency check
                $existing = Subscription::where('payment_reference', $reference)->first();
                if ($existing) {
                    return $this->success(['message' => 'Already processed']);
                }

                $subscription = Subscription::where('user_id', $userId)->first();
                if (!$subscription) {
                    return $this->error('Subscription not found', 404);
                }

                $subscription->update([
                    'plan' => SubscriptionPlan::Paid,
                    'paid_at' => now(),
                    'payment_reference' => $reference,
                    'next_billing_date' => now()->addMonth(),
                ]);

                Log::info("Paystack payment verified for user {$userId}, reference: {$reference}");
            }

            return $this->success(['message' => 'Webhook processed']);
        } catch (\Throwable $e) {
            Log::error('Paystack webhook error: ' . $e->getMessage());
            return $this->error('Webhook processing failed', 500);
        }
    }
}
