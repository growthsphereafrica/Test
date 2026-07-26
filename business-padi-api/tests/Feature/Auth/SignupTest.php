<?php

namespace Tests\Feature\Auth;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class SignupTest extends TestCase
{
    public function test_signup_with_valid_phone_succeeds(): void
    {
        $response = $this->postJson('/api/auth/signup', [
            'phone' => '0241234567',
        ]);

        $response->assertStatus(201)
            ->assertJson([
                'success' => true,
                'message' => 'Signup successful',
            ])
            ->assertJsonStructure([
                'data' => [
                    'user' => ['id', 'phone', 'email', 'profile', 'subscription', 'roles'],
                    'access_token',
                    'refresh_token',
                ],
            ]);

        $this->assertDatabaseHas('users', [
            'phone' => '0241234567',
            'email' => 'bp0241234567@businesspadi.com',
        ]);
    }

    public function test_signup_user_has_correct_email_format(): void
    {
        $this->postJson('/api/auth/signup', [
            'phone' => '0243334444',
        ])->assertStatus(201);

        $this->assertDatabaseHas('users', [
            'email' => 'bp0243334444@businesspadi.com',
        ]);
    }

    public function test_signup_with_duplicate_phone_fails(): void
    {
        $this->createUser(['phone' => '0241111111']);

        $response = $this->postJson('/api/auth/signup', [
            'phone' => '0241111111',
        ]);

        $response->assertStatus(422);
    }

    public function test_signup_without_phone_fails(): void
    {
        $response = $this->postJson('/api/auth/signup', []);

        $response->assertStatus(422);
        $this->assertArrayHasKey('phone', $response->json('error.details'));
    }

    public function test_signup_returns_valid_tokens(): void
    {
        $response = $this->postJson('/api/auth/signup', [
            'phone' => '0242222222',
        ]);

        $response->assertStatus(201);

        $data = $response->json('data');
        $this->assertNotEmpty($data['access_token']);
        $this->assertNotEmpty($data['refresh_token']);
        $this->assertStringContainsString('|', $data['access_token']);
    }

    public function test_signup_with_referral_code_succeeds(): void
    {
        $referrer = $this->createUser();
        $referrer->profile->update(['referral_code' => 'REF123']);

        $response = $this->postJson('/api/auth/signup', [
            'phone' => '0245551234',
            'referral_code' => 'REF123',
        ]);

        $response->assertStatus(201);
    }
}
