<?php

namespace Tests\Feature;

use Tests\TestCase;

class DebugTest extends TestCase
{
    public function test_referral_signup_error(): void
    {
        $referrer = $this->createUser();
        $referrer->profile->update(['referral_code' => 'REF123']);

        $response = $this->postJson('/api/auth/signup', [
            'phone' => '0245551234',
            'referral_code' => 'REF123',
        ]);

        $response->dump();
    }

    public function test_bulk_store_error(): void
    {
        $user = $this->actingAsUser();

        $response = $this->postJson('/api/transactions/bulk', [
            'transactions' => [
                ['type' => 'sale', 'amount' => 100, 'description' => 'Item 1'],
                ['type' => 'cost', 'amount' => 50, 'description' => 'Item 2'],
                ['type' => 'sale', 'amount' => 200, 'category' => 'food'],
            ],
        ]);

        $response->dump();
    }
}
