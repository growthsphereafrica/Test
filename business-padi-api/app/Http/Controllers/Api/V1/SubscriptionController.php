<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Subscription\UpdateBillingCycleRequest;
use App\Http\Requests\Subscription\UpdatePlanRequest;
use App\Http\Resources\SubscriptionResource;
use App\Services\SubscriptionService;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use OpenApi\Attributes as OA;

class SubscriptionController extends Controller
{
    use ApiResponse;

    public function __construct(
        private SubscriptionService $subscriptionService,
    ) {}

    #[OA\Get(
        path: "/api/subscription",
        tags: ["Subscriptions"],
        summary: "Get current subscription",
        description: "Returns the current subscription for the authenticated user, creating one if it does not exist",
        security: [["sanctum"]],
        responses: [
            new OA\Response(response: 200, description: "Success", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: true),
                    new OA\Property(property: "message", type: "string", example: "Success"),
                    new OA\Property(property: "data", type: "object", description: "Subscription"),
                ]
            )),
            new OA\Response(response: 401, description: "Unauthenticated", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: false),
                    new OA\Property(property: "message", type: "string"),
                ]
            )),
            new OA\Response(response: 500, description: "Server error", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: false),
                    new OA\Property(property: "message", type: "string"),
                ]
            )),
        ]
    )]
    public function show(Request $request): JsonResponse
    {
        try {
            $subscription = $this->subscriptionService->getOrCreateForUser($request->user()->id);

            return $this->success(new SubscriptionResource($subscription));
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch subscription: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Put(
        path: "/api/subscription/plan",
        tags: ["Subscriptions"],
        summary: "Update subscription plan",
        description: "Updates the plan for the authenticated user's subscription",
        security: [["sanctum"]],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                required: ["plan"],
                properties: [
                    new OA\Property(property: "plan", type: "string", enum: ["free", "basic", "pro", "enterprise"], example: "pro"),
                ]
            )
        ),
        responses: [
            new OA\Response(response: 200, description: "Plan updated successfully", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: true),
                    new OA\Property(property: "message", type: "string", example: "Plan updated successfully"),
                    new OA\Property(property: "data", type: "object", description: "Subscription"),
                ]
            )),
            new OA\Response(response: 401, description: "Unauthenticated", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: false),
                    new OA\Property(property: "message", type: "string"),
                ]
            )),
            new OA\Response(response: 422, description: "Validation error", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: false),
                    new OA\Property(property: "message", type: "string"),
                ]
            )),
            new OA\Response(response: 500, description: "Server error", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: false),
                    new OA\Property(property: "message", type: "string"),
                ]
            )),
        ]
    )]
    public function updatePlan(UpdatePlanRequest $request): JsonResponse
    {
        try {
            $subscription = $this->subscriptionService->updatePlan(
                $request->user()->id,
                $request->plan
            );

            return $this->success(
                new SubscriptionResource($subscription),
                'Plan updated successfully'
            );
        } catch (\Throwable $e) {
            return $this->error('Failed to update plan: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Put(
        path: "/api/subscription/billing",
        tags: ["Subscriptions"],
        summary: "Update billing cycle",
        description: "Updates the billing cycle for the authenticated user's subscription",
        security: [["sanctum"]],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                required: ["billing_cycle"],
                properties: [
                    new OA\Property(property: "billing_cycle", type: "string", enum: ["monthly", "yearly"], example: "monthly"),
                ]
            )
        ),
        responses: [
            new OA\Response(response: 200, description: "Billing cycle updated successfully", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: true),
                    new OA\Property(property: "message", type: "string", example: "Billing cycle updated successfully"),
                    new OA\Property(property: "data", type: "object", description: "Subscription"),
                ]
            )),
            new OA\Response(response: 401, description: "Unauthenticated", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: false),
                    new OA\Property(property: "message", type: "string"),
                ]
            )),
            new OA\Response(response: 422, description: "Validation error", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: false),
                    new OA\Property(property: "message", type: "string"),
                ]
            )),
            new OA\Response(response: 500, description: "Server error", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: false),
                    new OA\Property(property: "message", type: "string"),
                ]
            )),
        ]
    )]
    public function updateBillingCycle(UpdateBillingCycleRequest $request): JsonResponse
    {
        try {
            $subscription = $this->subscriptionService->updateBillingCycle(
                $request->user()->id,
                $request->billing_cycle
            );

            return $this->success(
                new SubscriptionResource($subscription),
                'Billing cycle updated successfully'
            );
        } catch (\Throwable $e) {
            return $this->error('Failed to update billing cycle: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Get(
        path: "/api/subscription/trial",
        tags: ["Subscriptions"],
        summary: "Get trial status",
        description: "Returns trial information for the authenticated user's subscription",
        security: [["sanctum"]],
        responses: [
            new OA\Response(response: 200, description: "Success", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: true),
                    new OA\Property(property: "message", type: "string", example: "Success"),
                    new OA\Property(property: "data", type: "object"),
                ]
            )),
            new OA\Response(response: 401, description: "Unauthenticated", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: false),
                    new OA\Property(property: "message", type: "string"),
                ]
            )),
            new OA\Response(response: 500, description: "Server error", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: false),
                    new OA\Property(property: "message", type: "string"),
                ]
            )),
        ]
    )]
    public function trial(Request $request): JsonResponse
    {
        try {
            $subscription = $this->subscriptionService->getOrCreateForUser($request->user()->id);
            $trialInfo = $this->subscriptionService->getTrialInfo($subscription);

            return $this->success($trialInfo);
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch trial status: ' . $e->getMessage(), 500);
        }
    }
}
