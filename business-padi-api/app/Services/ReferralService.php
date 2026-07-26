<?php

namespace App\Services;

use App\Models\Referral;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class ReferralService
{
    public function generateCode(): string
    {
        do {
            $code = 'BP-' . strtoupper(Str::random(6));
        } while (Referral::where('referral_code', $code)->exists());

        return $code;
    }

    public function getOrCreateCode(string $userId): string
    {
        $existing = Referral::where('referrer_user_id', $userId)->first();

        if ($existing) {
            return $existing->referral_code;
        }

        $code = $this->generateCode();

        Referral::create([
            'referrer_user_id' => $userId,
            'referred_user_id' => $userId,
            'referral_code' => $code,
        ]);

        return $code;
    }

    public function trackReferral(string $referrerUserId, string $referredUserId, string $code): ?Referral
    {
        if ($referrerUserId === $referredUserId) {
            return null;
        }

        $existing = Referral::where('referred_user_id', $referredUserId)->first();

        if ($existing) {
            return null;
        }

        return Referral::create([
            'referrer_user_id' => $referrerUserId,
            'referred_user_id' => $referredUserId,
            'referral_code' => $code,
        ]);
    }

    public function getStats(string $userId): array
    {
        $allReferrals = Referral::where('referrer_user_id', $userId)
            ->where('referrer_user_id', '!=', DB::raw('referred_user_id'))
            ->get();

        return [
            'total_referred' => $allReferrals->count(),
            'recent_referrals' => $allReferrals
                ->sortByDesc('created_at')
                ->take(10)
                ->values(),
        ];
    }

    public function getShareLink(string $userId, string $baseUrl): string
    {
        $code = $this->getOrCreateCode($userId);

        return rtrim($baseUrl, '/') . '/ref/' . $code;
    }
}
