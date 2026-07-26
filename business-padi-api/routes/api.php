<?php

use App\Http\Controllers\Api\V1\{
    AuthController,
    ProfileController,
    TransactionController,
    InventoryController,
    SubscriptionController,
    PensionController,
    NotificationController,
    ReferralController,
    NlpController,
    MediaController,
    AdminController,
    PaystackWebhookController,
};
use App\Http\Middleware\EnsureAdmin;
use Illuminate\Support\Facades\Route;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Support\Facades\RateLimiter;

RateLimiter::for('auth-signin', function (\Illuminate\Http\Request $request) {
    return Limit::perMinute(10)->by(
        $request->user()?->id ?: $request->ip()
    );
});

RateLimiter::for('api-global', function (\Illuminate\Http\Request $request) {
    return Limit::perMinute((int) env('RATE_LIMIT_PER_MINUTE', 60))->by(
        $request->user()?->id ?: $request->ip()
    );
});

// Webhook (no auth, no rate limit — Paystack sends these)
Route::post('/webhooks/paystack', [PaystackWebhookController::class, 'handle']);

// Public routes (rate limited)
Route::middleware(['throttle:auth-signin'])->group(function () {
    Route::post('/auth/signup', [AuthController::class, 'signup']);
    Route::post('/auth/signin', [AuthController::class, 'signin']);
});

// Protected routes
Route::middleware(['auth:sanctum', 'api.log', 'throttle:api-global'])->group(function () {
    // Auth
    Route::post('/auth/refresh', [AuthController::class, 'refresh']);
    Route::post('/auth/logout', [AuthController::class, 'logout']);
    Route::get('/auth/me', [AuthController::class, 'me']);

    // Profile
    Route::get('/profile', [ProfileController::class, 'show']);
    Route::put('/profile', [ProfileController::class, 'update']);
    Route::put('/profile/sound', [ProfileController::class, 'updateSound']);
    Route::post('/profile/avatar', [ProfileController::class, 'uploadAvatar']);

    // Transactions
    Route::get('/transactions/summary', [TransactionController::class, 'summary']);
    Route::get('/transactions/daily', [TransactionController::class, 'daily']);
    Route::get('/transactions', [TransactionController::class, 'index']);
    Route::post('/transactions', [TransactionController::class, 'store']);
    Route::post('/transactions/bulk', [TransactionController::class, 'bulkStore']);
    Route::get('/transactions/{id}', [TransactionController::class, 'show']);
    Route::delete('/transactions/{id}', [TransactionController::class, 'destroy']);
    Route::delete('/transactions', [TransactionController::class, 'clearAll']);

    // Inventory
    Route::get('/inventory/totals', [InventoryController::class, 'totals']);
    Route::get('/inventory', [InventoryController::class, 'index']);
    Route::post('/inventory', [InventoryController::class, 'store']);
    Route::put('/inventory/{id}', [InventoryController::class, 'update']);
    Route::delete('/inventory/{id}', [InventoryController::class, 'destroy']);
    Route::get('/inventory/{id}/moves', [InventoryController::class, 'moves']);
    Route::post('/inventory/moves', [InventoryController::class, 'storeMove']);

    // Subscription
    Route::get('/subscription', [SubscriptionController::class, 'show']);
    Route::put('/subscription/plan', [SubscriptionController::class, 'updatePlan']);
    Route::put('/subscription/billing', [SubscriptionController::class, 'updateBillingCycle']);
    Route::get('/subscription/trial', [SubscriptionController::class, 'trial']);

    // Pension
    Route::get('/pension', [PensionController::class, 'index']);
    Route::get('/pension/contributions', [PensionController::class, 'contributions']);
    Route::post('/pension/ensure-month', [PensionController::class, 'ensureMonth']);

    // Notifications
    Route::get('/notifications/unread-count', [NotificationController::class, 'unreadCount']);
    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::put('/notifications/{id}/read', [NotificationController::class, 'markRead']);
    Route::put('/notifications/read-all', [NotificationController::class, 'markAllRead']);

    // Referrals
    Route::get('/referral/code', [ReferralController::class, 'code']);
    Route::get('/referral/stats', [ReferralController::class, 'stats']);
    Route::get('/referral/share-link', [ReferralController::class, 'shareLink']);

    // NLP
    Route::post('/nlp/tts', [NlpController::class, 'tts']);
    Route::post('/nlp/translate', [NlpController::class, 'translate']);
    Route::post('/nlp/asr', [NlpController::class, 'asr']);

    // Media
    Route::post('/media/upload', [MediaController::class, 'store']);
    Route::get('/media', [MediaController::class, 'index']);
    Route::delete('/media/{id}', [MediaController::class, 'destroy']);

    // Admin
    Route::middleware(EnsureAdmin::class)->prefix('admin')->group(function () {
        Route::get('/users', [AdminController::class, 'users']);
        Route::get('/transactions', [AdminController::class, 'transactions']);
        Route::get('/inventory', [AdminController::class, 'inventory']);
        Route::get('/stock-moves', [AdminController::class, 'stockMoves']);
        Route::get('/export/transactions', [AdminController::class, 'exportTransactions']);
        Route::get('/export/inventory', [AdminController::class, 'exportInventory']);
        Route::post('/roles', [AdminController::class, 'assignRole']);
        Route::get('/stats', [AdminController::class, 'stats']);
    });

    // Health
    Route::get('/health', fn () => response()->json(['status' => 'ok', 'timestamp' => now()->toIso8601String()]));
});
