<?php

namespace Tests\Feature\Profile;

use App\Models\Profile;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ProfileTest extends TestCase
{
    public function test_show_profile_returns_data(): void
    {
        $user = $this->actingAsUser();

        $response = $this->getJson('/api/profile');

        $response->assertOk()
            ->assertJson([
                'success' => true,
            ])
            ->assertJsonStructure([
                'data' => ['user_id', 'phone', 'user_code', 'language_pref', 'sound_enabled'],
            ]);
    }

    public function test_update_profile_succeeds(): void
    {
        $user = $this->actingAsUser();

        $response = $this->putJson('/api/profile', [
            'language_pref' => 'twi',
        ]);

        $response->assertOk()
            ->assertJson(['message' => 'Profile updated successfully']);

        $this->assertDatabaseHas('profiles', [
            'user_id' => $user->id,
            'language_pref' => 'twi',
        ]);
    }

    public function test_update_sound_settings_succeeds(): void
    {
        $user = $this->actingAsUser();

        $response = $this->putJson('/api/profile/sound', [
            'sound_enabled' => false,
            'speaker_gender' => 'male',
            'speech_rate' => 1.2,
        ]);

        $response->assertOk();

        $this->assertDatabaseHas('profiles', [
            'user_id' => $user->id,
            'sound_enabled' => 0,
            'speaker_gender' => 'male',
        ]);
    }

    public function test_profile_has_referral_code(): void
    {
        $user = $this->actingAsUser();

        $response = $this->getJson('/api/profile');

        $response->assertOk()
            ->assertJsonStructure([
                'data' => ['referral_code', 'user_code'],
            ]);

        $this->assertNotEmpty($response->json('data.referral_code'));
    }

    public function test_unauthenticated_profile_returns_401(): void
    {
        $response = $this->getJson('/api/profile');

        $response->assertStatus(401);
    }
}
