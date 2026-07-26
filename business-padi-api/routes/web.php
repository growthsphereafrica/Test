<?php

use App\Http\Controllers\Api\V1\PaystackWebhookController;
use Illuminate\Support\Facades\Route;

Route::post('/webhooks/paystack', [PaystackWebhookController::class, 'handle']);
