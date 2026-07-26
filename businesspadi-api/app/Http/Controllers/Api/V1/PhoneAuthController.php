<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\SendOtpRequest;
use App\Http\Requests\Api\V1\VerifyOtpRequest;
use App\Http\Resources\UserResource;
use App\Models\Profile;
use App\Models\UserRole;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Cache;

class PhoneAuthController extends Controller
{
    public function sendOtp(SendOtpRequest $request): JsonResponse
    {
        $phone = $request->validated('phone');
        $code = str_pad(random_int(0, 999999), 6, '0', STR_PAD_LEFT);

        Cache::put("otp:{$phone}", $code, now()->addMinutes(5));

        $response = ['message' => 'OTP sent successfully.'];

        if (config('app.debug')) {
            $response['otp'] = $code;
        }

        return response()->json($response, 200);
    }

    public function verifyOtp(VerifyOtpRequest $request): JsonResponse
    {
        $validated = $request->validated();
        $phone = $validated['phone'];
        $code = $validated['code'];

        $cachedCode = Cache::get("otp:{$phone}");

        if ($cachedCode === null || $cachedCode !== $code) {
            return response()->json([
                'message' => 'Invalid or expired OTP.',
            ], 422);
        }

        $digits = preg_replace('/[^0-9]/', '', $phone);
        $email = 'bp' . $digits . '@businesspadi.app';

        $user = \App\Models\User::where('phone', $phone)->first();

        if (!$user) {
            $user = \App\Models\User::create([
                'name' => 'User ' . $digits,
                'email' => $email,
                'phone' => $phone,
                'password' => 'password',
            ]);

            Profile::create(['user_id' => $user->id]);

            UserRole::create([
                'user_id' => $user->id,
                'role' => 'user',
            ]);
        }

        Cache::forget("otp:{$phone}");

        $token = $user->createToken('auth-token')->plainTextToken;

        return response()->json([
            'data' => new UserResource($user->load(['profile', 'roles'])),
            'token' => $token,
        ], 200);
    }
}
