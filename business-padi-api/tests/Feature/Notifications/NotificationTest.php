<?php

namespace Tests\Feature\Notifications;

use App\Models\Notification;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class NotificationTest extends TestCase
{
    public function test_list_notifications_returns_notifications(): void
    {
        $user = $this->actingAsUser();

        $this->createNotification($user, ['title' => 'First']);
        $this->createNotification($user, ['title' => 'Second']);

        $response = $this->getJson('/api/notifications');

        $response->assertOk()
            ->assertJsonCount(2, 'data');
    }

    public function test_list_notifications_only_returns_own(): void
    {
        $user1 = $this->actingAsUser();
        $user2 = $this->createUser();

        $this->createNotification($user1, ['title' => 'Mine']);
        $this->createNotification($user2, ['title' => 'Theirs']);

        $response = $this->getJson('/api/notifications');

        $response->assertOk()
            ->assertJsonCount(1, 'data');
    }

    public function test_list_notifications_with_since_filter(): void
    {
        $user = $this->actingAsUser();

        $old = $this->createNotification($user, [
            'title' => 'Old',
            'created_at' => now()->subDays(5)->toDateTimeString(),
        ]);

        $new = $this->createNotification($user, [
            'title' => 'New',
            'created_at' => now()->toDateTimeString(),
        ]);

        $since = now()->subDays(2)->toIso8601String();
        $response = $this->getJson("/api/notifications?since={$since}");

        $response->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.title', 'New');
    }

    public function test_unread_count_returns_correct_count(): void
    {
        $user = $this->actingAsUser();

        $this->createNotification($user, ['read' => false]);
        $this->createNotification($user, ['read' => false]);
        $this->createNotification($user, ['read' => true]);

        $response = $this->getJson('/api/notifications/unread-count');

        $response->assertOk()
            ->assertJsonPath('data.unread_count', 2);
    }

    public function test_unread_count_with_no_notifications(): void
    {
        $this->actingAsUser();

        $response = $this->getJson('/api/notifications/unread-count');

        $response->assertOk()
            ->assertJsonPath('data.unread_count', 0);
    }

    public function test_mark_read_succeeds(): void
    {
        $user = $this->actingAsUser();

        $notification = $this->createNotification($user, ['read' => false]);

        $response = $this->putJson("/api/notifications/{$notification->id}/read");

        $response->assertOk()
            ->assertJson(['message' => 'Notification marked as read']);

        $this->assertDatabaseHas('notifications', [
            'id' => $notification->id,
            'read' => 1,
        ]);
    }

    public function test_mark_read_other_users_notification_fails(): void
    {
        $user1 = $this->actingAsUser();
        $user2 = $this->createUser();

        $notification = $this->createNotification($user2, ['read' => false]);

        $response = $this->putJson("/api/notifications/{$notification->id}/read");

        $response->assertStatus(404);
    }

    public function test_mark_read_nonexistent_notification_fails(): void
    {
        $this->actingAsUser();

        $response = $this->putJson('/api/notifications/nonexistent-id/read');

        $response->assertStatus(404);
    }

    public function test_mark_all_read_succeeds(): void
    {
        $user = $this->actingAsUser();

        $this->createNotification($user, ['read' => false]);
        $this->createNotification($user, ['read' => false]);
        $this->createNotification($user, ['read' => true]);

        $response = $this->putJson('/api/notifications/read-all');

        $response->assertOk()
            ->assertJsonPath('data.marked_count', 2)
            ->assertJson(['message' => 'All notifications marked as read']);

        $this->assertDatabaseCount('notifications', 3);
        $this->assertDatabaseHas('notifications', [
            'user_id' => $user->id,
            'read' => 1,
        ]);
    }

    public function test_mark_all_read_only_affects_own(): void
    {
        $user1 = $this->actingAsUser();
        $user2 = $this->createUser();

        $this->createNotification($user1, ['read' => false]);
        $this->createNotification($user2, ['read' => false]);

        $this->putJson('/api/notifications/read-all')->assertOk();

        $this->assertDatabaseHas('notifications', [
            'user_id' => $user2->id,
            'read' => 0,
        ]);
    }

    public function test_unauthenticated_notifications_returns_401(): void
    {
        $response = $this->getJson('/api/notifications');

        $response->assertStatus(401);
    }

    public function test_notifications_ordered_by_created_at_desc(): void
    {
        $user = $this->actingAsUser();

        $first = $this->createNotification($user, [
            'title' => 'First',
            'created_at' => now()->subHours(2)->toDateTimeString(),
        ]);

        $second = $this->createNotification($user, [
            'title' => 'Second',
            'created_at' => now()->toDateTimeString(),
        ]);

        $response = $this->getJson('/api/notifications');

        $response->assertOk()
            ->assertJsonPath('data.0.title', 'Second')
            ->assertJsonPath('data.1.title', 'First');
    }
}
