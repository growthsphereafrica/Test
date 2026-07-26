<?php

namespace App\Services;

use App\Enums\NotificationType;
use App\Models\Notification;
use Illuminate\Support\Collection;

class NotificationService
{
    public function createForUser(string $userId, string $title, string $body, string $type = 'info'): Notification
    {
        return Notification::create([
            'user_id' => $userId,
            'title' => $title,
            'body' => $body,
            'type' => NotificationType::tryFrom($type) ?? NotificationType::Info,
            'read' => false,
        ]);
    }

    public function createBulk(array $userIds, string $title, string $body, string $type = 'info'): Collection
    {
        $notificationType = NotificationType::tryFrom($type) ?? NotificationType::Info;
        $now = now();
        $records = [];

        foreach ($userIds as $userId) {
            $records[] = [
                'user_id' => $userId,
                'title' => $title,
                'body' => $body,
                'type' => $notificationType,
                'read' => false,
                'created_at' => $now,
            ];
        }

        Notification::insert($records);

        return Notification::where('title', $title)
            ->where('body', $body)
            ->whereIn('user_id', $userIds)
            ->where('created_at', $now)
            ->get();
    }

    public function getUnreadCount(string $userId): int
    {
        return Notification::where('user_id', $userId)
            ->where('read', false)
            ->count();
    }

    public function markAsRead(string $notificationId, string $userId): bool
    {
        return (bool) Notification::where('id', $notificationId)
            ->where('user_id', $userId)
            ->update(['read' => true]);
    }

    public function markAllAsRead(string $userId): int
    {
        return Notification::where('user_id', $userId)
            ->where('read', false)
            ->update(['read' => true]);
    }

    public function getRecent(string $userId, int $limit = 50): Collection
    {
        return Notification::where('user_id', $userId)
            ->orderByDesc('created_at')
            ->limit($limit)
            ->get();
    }

    public function getSince(string $userId, string $since): Collection
    {
        return Notification::where('user_id', $userId)
            ->where('created_at', '>', $since)
            ->orderByDesc('created_at')
            ->get();
    }
}
