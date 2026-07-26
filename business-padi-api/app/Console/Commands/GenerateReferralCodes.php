<?php

namespace App\Console\Commands;

use App\Models\Profile;
use Illuminate\Console\Command;

class GenerateReferralCodes extends Command
{
    protected $signature = 'referrals:generate-codes';
    protected $description = 'Generate BP-XXXX referral codes for profiles that do not have one';

    public function handle(): int
    {
        $profiles = Profile::whereNull('referral_code')
            ->orWhere('referral_code', '')
            ->get();

        $generated = 0;

        foreach ($profiles as $profile) {
            $code = 'BP-' . strtoupper(substr(uniqid(), -4));
            $profile->update(['referral_code' => $code]);
            $generated++;
        }

        $this->info("Generated {$generated} referral codes");
        return self::SUCCESS;
    }
}
