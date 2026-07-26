<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Profile\UpdateProfileRequest;
use App\Http\Requests\Profile\UpdateSoundRequest;
use App\Http\Resources\ProfileResource;
use App\Models\Profile;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use OpenApi\Attributes as OA;

#[OA\Tag(name: "Profile")]
class ProfileController extends Controller
{
    use ApiResponse;

    #[OA\Get(
        path: "/api/profile",
        tags: ["Profile"],
        summary: "Get authenticated user's profile",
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
                            new OA\Property(property: "data", type: "object", description: "Profile resource"),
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
                            new OA\Property(property: "message", type: "string", example: "Failed to fetch profile"),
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
    public function show(Request $request): JsonResponse
    {
        try {
            $profile = $request->user()->profile;

            if (!$profile) {
                $userCode = DB::select("SELECT nextval('public.user_code_seq') as code")[0]->code;

                $profile = Profile::create([
                    'user_id' => $request->user()->id,
                    'phone' => $request->user()->phone,
                    'user_code' => 'BP-' . $userCode,
                ]);
            }

            return $this->success(new ProfileResource($profile));
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch profile: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Put(
        path: "/api/profile",
        tags: ["Profile"],
        summary: "Update user profile",
        security: [["sanctum"]],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\MediaType(
                mediaType: "application/json",
                schema: new OA\Schema(
                    properties: [
                        new OA\Property(property: "phone", type: "string", maxLength: 20, example: "+233501234567", description: "Phone number (digits, plus, spaces, hyphens)"),
                        new OA\Property(property: "momo", type: "string", maxLength: 20, example: "+233509876543", description: "MoMo number"),
                        new OA\Property(property: "referral_code", type: "string", maxLength: 20, example: "BP-12345"),
                        new OA\Property(property: "language_pref", type: "string", enum: ["twi", "en", "both"], example: "en"),
                        new OA\Property(property: "name", type: "string", example: "John Doe"),
                    ]
                )
            )
        ),
        responses: [
            new OA\Response(
                response: 200,
                description: "Profile updated successfully",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: true),
                            new OA\Property(property: "message", type: "string", example: "Profile updated successfully"),
                            new OA\Property(property: "data", type: "object", description: "Updated profile resource"),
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
                description: "Profile not found",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: false),
                            new OA\Property(property: "message", type: "string", example: "Profile not found"),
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
                            new OA\Property(property: "message", type: "string", example: "Failed to update profile"),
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
    public function update(UpdateProfileRequest $request): JsonResponse
    {
        try {
            $profile = $request->user()->profile;

            if (!$profile) {
                return $this->error('Profile not found', 404);
            }

            $profile->update($request->validated());

            if ($request->has('name')) {
                $request->user()->update(['name' => $request->name]);
            }

            return $this->success(
                new ProfileResource($profile->fresh()),
                'Profile updated successfully'
            );
        } catch (\Throwable $e) {
            return $this->error('Failed to update profile: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Put(
        path: "/api/profile/sound",
        tags: ["Profile"],
        summary: "Update sound preferences",
        security: [["sanctum"]],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\MediaType(
                mediaType: "application/json",
                schema: new OA\Schema(
                    properties: [
                        new OA\Property(property: "sound_enabled", type: "boolean", example: true),
                        new OA\Property(property: "speaker_gender", type: "string", enum: ["female", "male"], example: "female"),
                        new OA\Property(property: "speech_rate", type: "number", format: "float", minimum: 0.5, maximum: 2.0, example: 1.0),
                        new OA\Property(property: "speech_pitch", type: "number", format: "float", minimum: 0.5, maximum: 2.0, example: 1.0),
                    ]
                )
            )
        ),
        responses: [
            new OA\Response(
                response: 200,
                description: "Sound preferences updated successfully",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: true),
                            new OA\Property(property: "message", type: "string", example: "Sound preferences updated successfully"),
                            new OA\Property(property: "data", type: "object", description: "Updated profile resource"),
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
                description: "Profile not found",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: false),
                            new OA\Property(property: "message", type: "string", example: "Profile not found"),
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
                            new OA\Property(property: "message", type: "string", example: "Failed to update sound preferences"),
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
    public function updateSound(UpdateSoundRequest $request): JsonResponse
    {
        try {
            $profile = $request->user()->profile;

            if (!$profile) {
                return $this->error('Profile not found', 404);
            }

            $profile->update($request->validated());

            return $this->success(
                new ProfileResource($profile->fresh()),
                'Sound preferences updated successfully'
            );
        } catch (\Throwable $e) {
            return $this->error('Failed to update sound preferences: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Post(
        path: "/api/profile/avatar",
        tags: ["Profile"],
        summary: "Upload user avatar image",
        security: [["sanctum"]],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\MediaType(
                mediaType: "multipart/form-data",
                schema: new OA\Schema(
                    required: ["avatar"],
                    properties: [
                        new OA\Property(
                            property: "avatar",
                            type: "string",
                            format: "binary",
                            description: "Image file (jpg, jpeg, png, webp). Max 5MB."
                        ),
                    ]
                )
            )
        ),
        responses: [
            new OA\Response(
                response: 200,
                description: "Avatar uploaded successfully",
                content: new OA\MediaType(
                    mediaType: "application/json",
                    schema: new OA\Schema(
                        properties: [
                            new OA\Property(property: "success", type: "boolean", example: true),
                            new OA\Property(property: "message", type: "string", example: "Avatar uploaded successfully"),
                            new OA\Property(property: "data", type: "object", description: "Updated profile resource"),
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
                            new OA\Property(property: "message", type: "string", example: "Failed to upload avatar"),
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
    public function uploadAvatar(Request $request): JsonResponse
    {
        try {
            $request->validate([
                'avatar' => ['required', 'file', 'max:5120', 'mimes:jpg,jpeg,png,webp'],
            ]);

            $user = $request->user();
            $file = $request->file('avatar');
            $path = "media/{$user->id}/avatars";

            $fileName = 'avatar_' . time() . '.' . $file->getClientOriginalExtension();
            $storedPath = $file->storeAs($path, $fileName, 'private');

            $profile = $user->profile;

            if ($profile && $profile->avatar_url) {
                $oldPath = str_replace('private/', '', $profile->avatar_url);
                Storage::disk('private')->delete($oldPath);
            }

            if (!$profile) {
                $profile = Profile::create([
                    'user_id' => $user->id,
                    'phone' => $user->phone,
                    'user_code' => 'BP-' . DB::select("SELECT nextval('public.user_code_seq') as code")[0]->code,
                ]);
            }

            $profile->update(['avatar_url' => $storedPath]);

            return $this->success(
                new ProfileResource($profile->fresh()),
                'Avatar uploaded successfully'
            );
        } catch (\Throwable $e) {
            return $this->error('Failed to upload avatar: ' . $e->getMessage(), 500);
        }
    }
}
