<?php

namespace Tests\Feature\Auth;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class SigninTest extends TestCase
{
    public function test_signin_with_valid_credentials_succeeds(): void
    {
        $phone = '0241234567';
        $this->createUser(['phone' => $phone]);

        $response = $this->postJson('/api/auth/signin', [
            'phone' => $phone,
            'password' => $phone,
        ]);

        $response->assertOk()
            ->assertJson([
                'success' => true,
                'message' => 'Signin successful',
            ])
            ->assertJsonStructure([
                'data' => [
                    'user' => ['id', 'phone', 'email', 'profile', 'subscription', 'roles'],
                    'access_token',
                    'refresh_token',
                ],
            ]);
    }

    public function test_signin_with_wrong_password_fails(): void
    {
        $phone = '0241234567';
        $this->createUser(['phone' => $phone]);

        $response = $this->postJson('/api/auth/signin', [
            'phone' => $phone,
            'password' => 'wrongpassword',
        ]);

        $response->assertStatus(401)
            ->assertJson([
                'success' => false,
            ]);
    }

    public function test_signin_with_nonexistent_phone_fails(): void
    {
        $response = $this->postJson('/api/auth/signin', [
            'phone' => '0249999999',
            'password' => '0249999999',
        ]);

        $response->assertStatus(401);
    }

    public function test_signin_without_phone_fails(): void
    {
        $response = $this->postJson('/api/auth/signin', [
            'password' => 'somepassword',
        ]);

        $response->assertStatus(422);
        $this->assertArrayHasKey('phone', $response->json('error.details'));
    }

    public function test_signin_without_password_fails(): void
    {
        $response = $this->postJson('/api/auth/signin', [
            'phone' => '0241234567',
        ]);

        $response->assertStatus(422);
        $this->assertArrayHasKey('password', $response->json('error.details'));
    }

    public function test_signin_returns_user_with_roles(): void
    {
        $phone = '0245556666';
        $this->createUser(['phone' => $phone]);

        $response = $this->postJson('/api/auth/signin', [
            'phone' => $phone,
            'password' => $phone,
        ]);

        $response->assertOk();

        $roles = $response->json('data.user.roles');
        $this->assertContains('user', $roles);
    }

    public function test_signin_tokens_are_usable(): void
    {
        $phone = '0247778888';
        $this->createUser(['phone' => $phone]);

        $response = $this->postJson('/api/auth/signin', [
            'phone' => $phone,
            'password' => $phone,
        ]);

        $token = $response->json('data.access_token');

        $meResponse = $this->withHeader('Authorization', 'Bearer ' . $token)
            ->getJson('/api/auth/me');

        $meResponse->assertOk()
            ->assertJsonPath('data.phone', $phone);
    }
}
