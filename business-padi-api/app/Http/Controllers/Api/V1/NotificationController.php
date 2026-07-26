<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\NotificationResource;
use App\Services\NotificationService;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use OpenApi\Attributes as OA;

class NotificationController extends Controller
{
    use ApiResponse;

    public function __construct(
        private NotificationService $notificationService,
    ) {}

    #[OA\Get(
        path: "/api/notifications",
        tags: ["Notifications"],
        summary: "Get recent notifications",
        security: [["sanctum"]],
        parameters: [
            new OA\Parameter(
                name: "since",
                in: "query",
                required: false,
                description: "ISO 8601 timestamp to fetch notifications since",
                schema: new OA\Schema(type: "string", format: "date-time")
            ),
        ],
        responses: [
            new OA\Response(
                response: 200,
                description: "Success",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: true),
                            new OA\Property(property: "message", type: "string", example: "Success"),
                            new OA\Property(
                                property: "data",
                                type: "array",
                                items: new OA\Items(type: "object", description: "Notification resource")
                            ),
                        ]
                    )
                )
            ),
            new OA\Response(
                response: 401,
                description: "Unauthenticated",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: false),
                            new OA\Property(property: "message", type: "string", example: "Unauthenticated"),
                            new OA\Property(
                                property: "error",
                                type: "object",
                                properties: [
                                    new OA\Property(property: "message", type: "string"),
                                    new OA\Property(property: "code", type: "string"),
                                    new OA\Property(property: "details", type: "null"),
                                ]
                            ),
                        ]
                    )
                )
            ),
            new OA\Response(
                response: 500,
                description: "Server error",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: false),
                            new OA\Property(property: "message", type: "string", example: "Failed to fetch notifications"),
                            new OA\Property(
                                property: "error",
                                type: "object",
                                properties: [
                                    new OA\Property(property: "message", type: "string"),
                                    new OA\Property(property: "code", type: "string"),
                                    new OA\Property(property: "details", type: "null"),
                                ]
                            ),
                        ]
                    )
                )
            ),
        ]
    )]
    public function index(Request $request): JsonResponse
    {
        try {
            $userId = $request->user()->id;

            if ($request->filled('since')) {
                $notifications = $this->notificationService->getSince($userId, $request->since);
            } else {
                $notifications = $this->notificationService->getRecent($userId, 50);
            }

            return $this->success(NotificationResource::collection($notifications));
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch notifications: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Get(
        path: "/api/notifications/unread-count",
        tags: ["Notifications"],
        summary: "Get count of unread notifications",
        security: [["sanctum"]],
        responses: [
            new OA\Response(
                response: 200,
                description: "Success",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: true),
                            new OA\Property(property: "message", type: "string", example: "Success"),
                            new OA\Property(
                                property: "data",
                                type: "object",
                                properties: [
                                    new OA\Property(property: "unread_count", type: "integer", example: 5),
                                ]
                            ),
                        ]
                    )
                )
            ),
            new OA\Response(
                response: 401,
                description: "Unauthenticated",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: false),
                            new OA\Property(property: "message", type: "string", example: "Unauthenticated"),
                            new OA\Property(
                                property: "error",
                                type: "object",
                                properties: [
                                    new OA\Property(property: "message", type: "string"),
                                    new OA\Property(property: "code", type: "string"),
                                    new OA\Property(property: "details", type: "null"),
                                ]
                            ),
                        ]
                    )
                )
            ),
            new OA\Response(
                response: 500,
                description: "Server error",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: false),
                            new OA\Property(property: "message", type: "string", example: "Failed to fetch unread count"),
                            new OA\Property(
                                property: "error",
                                type: "object",
                                properties: [
                                    new OA\Property(property: "message", type: "string"),
                                    new OA\Property(property: "code", type: "string"),
                                    new OA\Property(property: "details", type: "null"),
                                ]
                            ),
                        ]
                    )
                )
            ),
        ]
    )]
    public function unreadCount(Request $request): JsonResponse
    {
        try {
            $count = $this->notificationService->getUnreadCount($request->user()->id);

            return $this->success(['unread_count' => $count]);
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch unread count: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Put(
        path: "/api/notifications/{id}/read",
        tags: ["Notifications"],
        summary: "Mark a notification as read",
        security: [["sanctum"]],
        parameters: [
            new OA\Parameter(
                name: "id",
                in: "path",
                required: true,
                description: "Notification ID",
                schema: new OA\Schema(type: "string")
            ),
        ],
        responses: [
            new OA\Response(
                response: 200,
                description: "Notification marked as read",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: true),
                            new OA\Property(property: "message", type: "string", example: "Notification marked as read"),
                            new OA\Property(property: "data", type: "null", example: null),
                        ]
                    )
                )
            ),
            new OA\Response(
                response: 401,
                description: "Unauthenticated",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: false),
                            new OA\Property(property: "message", type: "string", example: "Unauthenticated"),
                            new OA\Property(
                                property: "error",
                                type: "object",
                                properties: [
                                    new OA\Property(property: "message", type: "string"),
                                    new OA\Property(property: "code", type: "string"),
                                    new OA\Property(property: "details", type: "null"),
                                ]
                            ),
                        ]
                    )
                )
            ),
            new OA\Response(
                response: 404,
                description: "Notification not found",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: false),
                            new OA\Property(property: "message", type: "string", example: "Notification not found"),
                            new OA\Property(
                                property: "error",
                                type: "object",
                                properties: [
                                    new OA\Property(property: "message", type: "string"),
                                    new OA\Property(property: "code", type: "string"),
                                    new OA\Property(property: "details", type: "null"),
                                ]
                            ),
                        ]
                    )
                )
            ),
            new OA\Response(
                response: 500,
                description: "Server error",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: false),
                            new OA\Property(property: "message", type: "string", example: "Failed to mark notification as read"),
                            new OA\Property(
                                property: "error",
                                type: "object",
                                properties: [
                                    new OA\Property(property: "message", type: "string"),
                                    new OA\Property(property: "code", type: "string"),
                                    new OA\Property(property: "details", type: "null"),
                                ]
                            ),
                        ]
                    )
                )
            ),
        ]
    )]
    public function markRead(Request $request, string $id): JsonResponse
    {
        try {
            $updated = $this->notificationService->markAsRead($id, $request->user()->id);

            if (!$updated) {
                return $this->error('Notification not found', 404);
            }

            return $this->success(null, 'Notification marked as read');
        } catch (\Throwable $e) {
            return $this->error('Failed to mark notification as read: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Put(
        path: "/api/notifications/read-all",
        tags: ["Notifications"],
        summary: "Mark all notifications as read",
        security: [["sanctum"]],
        responses: [
            new OA\Response(
                response: 200,
                description: "All notifications marked as read",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: true),
                            new OA\Property(property: "message", type: "string", example: "All notifications marked as read"),
                            new OA\Property(
                                property: "data",
                                type: "object",
                                properties: [
                                    new OA\Property(property: "marked_count", type: "integer", example: 12),
                                ]
                            ),
                        ]
                    )
                )
            ),
            new OA\Response(
                response: 401,
                description: "Unauthenticated",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: false),
                            new OA\Property(property: "message", type: "string", example: "Unauthenticated"),
                            new OA\Property(
                                property: "error",
                                type: "object",
                                properties: [
                                    new OA\Property(property: "message", type: "string"),
                                    new OA\Property(property: "code", type: "string"),
                                    new OA\Property(property: "details", type: "null"),
                                ]
                            ),
                        ]
                    )
                )
            ),
            new OA\Response(
                response: 500,
                description: "Server error",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: false),
                            new OA\Property(property: "message", type: "string", example: "Failed to mark all as read"),
                            new OA\Property(
                                property: "error",
                                type: "object",
                                properties: [
                                    new OA\Property(property: "message", type: "string"),
                                    new OA\Property(property: "code", type: "string"),
                                    new OA\Property(property: "details", type: "null"),
                                ]
                            ),
                        ]
                    )
                )
            ),
        ]
    )]
    public function markAllRead(Request $request): JsonResponse
    {
        try {
            $count = $this->notificationService->markAllAsRead($request->user()->id);

            return $this->success([
                'marked_count' => $count,
            ], 'All notifications marked as read');
        } catch (\Throwable $e) {
            return $this->error('Failed to mark all as read: ' . $e->getMessage(), 500);
        }
    }
}
