<?php

return [
    'monthly' => env('PAYSTACK_MONTHLY_AMOUNT', 200),
    'yearly' => env('PAYSTACK_YEARLY_AMOUNT', 2000),
    'currency' => 'GHS',
    'secret_key' => env('PAYSTACK_SECRET_KEY'),
    'public_key' => env('PAYSTACK_PUBLIC_KEY'),
    'webhook_secret' => env('PAYSTACK_WEBHOOK_SECRET'),
];
