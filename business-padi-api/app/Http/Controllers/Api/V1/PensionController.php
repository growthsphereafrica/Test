<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\PensionContributionResource;
use App\Services\PensionService;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class PensionController extends Controller
{
    use ApiResponse;

    public function __construct(
        private PensionService $pensionService,
    ) {}

    public function index(Request $request): JsonResponse
    {
        try {
            $summary = $this->pensionService->getSummary($request->user()->id);

            return $this->success($summary);
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch pension summary: ' . $e->getMessage(), 500);
        }
    }

    public function contributions(Request $request): JsonResponse
    {
        try {
            $contributions = $this->pensionService->listContributions($request->user()->id);

            return $this->success(PensionContributionResource::collection($contributions));
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch contributions: ' . $e->getMessage(), 500);
        }
    }

    public function ensureMonth(Request $request): JsonResponse
    {
        try {
            $contribution = $this->pensionService->ensureCurrentMonth($request->user()->id);

            return $this->success(
                new PensionContributionResource($contribution),
                'Monthly contribution ensured',
                201
            );
        } catch (\Throwable $e) {
            return $this->error('Failed to ensure monthly contribution: ' . $e->getMessage(), 500);
        }
    }
}
