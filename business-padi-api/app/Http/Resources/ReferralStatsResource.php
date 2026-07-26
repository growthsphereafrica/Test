<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ReferralStatsResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'referral_code' => $this->resource['referral_code'],
            'total_referred' => $this->resource['total_referred'],
            'recent_referrals' => collect($this->resource['recent_referrals'] ?? [])->map(fn (array $referral) => [
                'id' => $referral['id'],
                'referred_user_id' => $referral['referred_user_id'],
                'created_at' => $referral['created_at'],
            ]),
        ];
    }
}
