<?php

namespace App\Http\Controllers\Api\V1;

use App\Exceptions\ApiException;
use App\Http\Controllers\Controller;
use App\Http\Requests\Auth\PhoneSigninRequest;
use App\Http\Requests\Auth\PhoneSignupRequest;
use App\Http\Resources\UserResource;
use App\Models\Profile;
use App\Models\User;
use App\Services\ReferralService;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use OpenApi\Attributes as OA;

#[OA\Info(
    title: "Business Padi API",
    version: "1.0.0",
    description: "Unified REST API for the Business Padi platform. Handles auth, transactions, inventory, subscriptions, notifications, referrals, and admin operations."
)]
#[OA\Server(
    url: "https://api.businesspadi.com",
    description: "Production API Server"
)]
#[OA\SecurityScheme(
    securityScheme: "sanctum",
    type: "http",
    scheme: "bearer",
    bearerFormat: "Personal Access Token",
    description: "Authenticate using a Sanctum personal access token."
)]
class AuthController extends Controller
{
    use ApiResponse;

    public function __construct(
        private ReferralService $referralService,
    ) {}

    #[OA\Post(
        path: "/api/auth/signup",
        tags: ["Auth"],
        summary: "Register a new user account",
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\MediaType(
                mediaType: "application/json",
                schema: new OA\Schema(
                    required: ["phone"],
                    properties: [
                        new OA\Property(property: "phone", type: "string", maxLength: 20, example: "+233501234567"),
                        new OA\Property(property: "referral_code", type: "string", maxLength: 20, example: "BP-12345"),
                    ]
                )
            )
        ),
        responses: [
            new OA\Response(
                response: 201,
                description: "Signup successful",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: true),
                            new OA\Property(property: "message", type: "string", example: "Signup successful"),
                            new OA\Property(
                                property: "data",
                                type: "object",
                                properties: [
                                    new OA\Property(property: "access_token", type: "string"),
                                    new OA\Property(property: "refresh_token", type: "string"),
                                    new OA\Property(property: "user", type: "object"),
                                ]
                            ),
                        ]
                    )
                )
            ),
            new OA\Response(
                response: 422,
                description: "Validation error",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: false),
                            new OA\Property(property: "message", type: "string", example: "Validation failed"),
                            new OA\Property(
                                property: "error",
                                type: "object",
                                properties: [
                                    new OA\Property(property: "message", type: "string"),
                                    new OA\Property(property: "code", type: "string"),
                                    new OA\Property(property: "details", type: "object"),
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
                            new OA\Property(property: "message", type: "string", example: "Signup failed"),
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
    public function signup(PhoneSignupRequest $request): JsonResponse
    {
        try {
            return DB::transaction(function () use ($request) {
                $digits = preg_replace('/\D/', '', $request->phone);
                $email = "bp{$digits}@businesspadi.com";

                $user = User::create([
                    'phone' => $request->phone,
                    'email' => $email,
                    'password' => Hash::make($request->phone),
                ]);

                // Profile, Subscription, and UserRole are auto-created by UserObserver

                if ($request->filled('referral_code')) {
                    $referrer = Profile::where('referral_code', $request->referral_code)
                        ->where('user_id', '!=', $user->id)
                        ->first();

                    if ($referrer) {
                        $this->referralService->trackReferral(
                            $referrer->user_id,
                            $user->id,
                            $request->referral_code
                        );
                    }
                }

                $token = $user->createToken('auth-token');
                $plainTextToken = $token->plainTextToken;
                $refreshToken = $user->createToken('refresh-token')->plainTextToken;

                return $this->success([
                    'user' => new UserResource($user->load('profile', 'subscription', 'roles')),
                    'access_token' => $plainTextToken,
                    'refresh_token' => $refreshToken,
                ], 'Signup successful', 201);
            });
        } catch (\Throwable $e) {
            return $this->error('Signup failed: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Post(
        path: "/api/auth/signin",
        tags: ["Auth"],
        summary: "Sign in with phone and password",
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\MediaType(
                mediaType: "application/json",
                schema: new OA\Schema(
                    required: ["phone", "password"],
                    properties: [
                        new OA\Property(property: "phone", type: "string", maxLength: 20, example: "+233501234567"),
                        new OA\Property(property: "password", type: "string", example: "secret123"),
                    ]
                )
            )
        ),
        responses: [
            new OA\Response(
                response: 200,
                description: "Signin successful",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: true),
                            new OA\Property(property: "message", type: "string", example: "Signin successful"),
                            new OA\Property(
                                property: "data",
                                type: "object",
                                properties: [
                                    new OA\Property(property: "access_token", type: "string"),
                                    new OA\Property(property: "refresh_token", type: "string"),
                                    new OA\Property(property: "user", type: "object"),
                                ]
                            ),
                        ]
                    )
                )
            ),
            new OA\Response(
                response: 401,
                description: "Invalid credentials",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: false),
                            new OA\Property(property: "message", type: "string", example: "Invalid phone or password"),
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
                response: 422,
                description: "Validation error",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: false),
                            new OA\Property(property: "message", type: "string", example: "Validation failed"),
                            new OA\Property(
                                property: "error",
                                type: "object",
                                properties: [
                                    new OA\Property(property: "message", type: "string"),
                                    new OA\Property(property: "code", type: "string"),
                                    new OA\Property(property: "details", type: "object"),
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
                            new OA\Property(property: "message", type: "string", example: "Signin failed"),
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
    public function signin(PhoneSigninRequest $request): JsonResponse
    {
        try {
            $user = User::where('phone', $request->phone)->first();

            if (!$user || !Hash::check($request->password, $user->password)) {
                return $this->error('Invalid phone or password', 401);
            }

            $token = $user->createToken('auth-token');
            $plainTextToken = $token->plainTextToken;
            $refreshToken = $user->createToken('refresh-token')->plainTextToken;

            return $this->success([
                'user' => new UserResource($user->load('profile', 'subscription', 'roles')),
                'access_token' => $plainTextToken,
                'refresh_token' => $refreshToken,
            ], 'Signin successful');
        } catch (\Throwable $e) {
            return $this->error('Signin failed: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Post(
        path: "/api/auth/refresh",
        tags: ["Auth"],
        summary: "Refresh authentication tokens",
        security: [["sanctum"]],
        responses: [
            new OA\Response(
                response: 200,
                description: "Token refreshed successfully",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: true),
                            new OA\Property(property: "message", type: "string", example: "Token refreshed successfully"),
                            new OA\Property(
                                property: "data",
                                type: "object",
                                properties: [
                                    new OA\Property(property: "access_token", type: "string"),
                                    new OA\Property(property: "refresh_token", type: "string"),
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
                            new OA\Property(property: "message", type: "string", example: "Token refresh failed"),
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
    public function refresh(Request $request): JsonResponse
    {
        try {
            $user = $request->user();
            $user->tokens()->delete();

            $token = $user->createToken('auth-token');
            $plainTextToken = $token->plainTextToken;
            $refreshToken = $user->createToken('refresh-token')->plainTextToken;

            return $this->success([
                'access_token' => $plainTextToken,
                'refresh_token' => $refreshToken,
            ], 'Token refreshed successfully');
        } catch (\Throwable $e) {
            return $this->error('Token refresh failed: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Post(
        path: "/api/auth/logout",
        tags: ["Auth"],
        summary: "Log out and revoke current token",
        security: [["sanctum"]],
        responses: [
            new OA\Response(
                response: 204,
                description: "Logged out successfully (no content)",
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
                            new OA\Property(property: "message", type: "string", example: "Logout failed"),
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
    public function logout(Request $request): JsonResponse
    {
        try {
            $request->user()->currentAccessToken()->delete();

            return $this->noContent();
        } catch (\Throwable $e) {
            return $this->error('Logout failed: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Get(
        path: "/api/auth/me",
        tags: ["Auth"],
        summary: "Get authenticated user profile",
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
                                description: "User resource with profile, subscription, and roles"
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
                            new OA\Property(property: "message", type: "string", example: "Failed to fetch user"),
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
    public function me(Request $request): JsonResponse
    {
        try {
            $user = $request->user()->load('profile', 'subscription', 'roles');

            return $this->success(new UserResource($user));
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch user: ' . $e->getMessage(), 500);
        }
    }
}
