<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Services\ReferralService;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ReferralController extends Controller
{
    use ApiResponse;

    public function __construct(
        private ReferralService $referralService,
    ) {}

    public function code(Request $request): JsonResponse
    {
        try {
            $code = $this->referralService->getOrCreateCode($request->user()->id);

            return $this->success(['referral_code' => $code]);
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch referral code: ' . $e->getMessage(), 500);
        }
    }

    public function stats(Request $request): JsonResponse
    {
        try {
            $stats = $this->referralService->getStats($request->user()->id);

            return $this->success([
                'total_referred' => $stats['total_referred'],
                'recent_referrals' => $stats['recent_referrals'],
            ]);
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch referral stats: ' . $e->getMessage(), 500);
        }
    }

    public function shareLink(Request $request): JsonResponse
    {
        try {
            $baseUrl = config('app.url', 'https://businesspadi.com');
            $link = $this->referralService->getShareLink($request->user()->id, $baseUrl);

            return $this->success(['share_link' => $link]);
        } catch (\Throwable $e) {
            return $this->error('Failed to generate share link: ' . $e->getMessage(), 500);
        }
    }
}
