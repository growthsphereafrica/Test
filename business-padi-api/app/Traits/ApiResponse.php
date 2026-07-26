<?php

namespace App\Traits;

use Illuminate\Http\JsonResponse;

trait ApiResponse
{
    protected function success(mixed $data = null, string $message = 'Success', int $code = 200, array $meta = []): JsonResponse
    {
        $response = ['success' => true, 'message' => $message, 'data' => $data];

        if (!empty($meta)) {
            $response['meta'] = $meta;
        }

        return response()->json($response, $code);
    }

    protected function error(string $message = 'Error', int $code = 400, mixed $details = null): JsonResponse
    {
        $response = ['success' => false, 'error' => ['message' => $message, 'code' => strtoupper(str_replace(' ', '_', $message))]];

        if ($details !== null) {
            $response['error']['details'] = $details;
        }

        return response()->json($response, $code);
    }

    protected function paginated($paginator, string $resourceClass): JsonResponse
    {
        $resource = $resourceClass::collection($paginator->items());

        return response()->json([
            'success' => true,
            'data' => $resource,
            'meta' => [
                'current_page' => $paginator->currentPage(),
                'per_page' => $paginator->perPage(),
                'total' => $paginator->total(),
                'last_page' => $paginator->lastPage(),
            ],
        ]);
    }

    protected function noContent(): JsonResponse
    {
        return response()->json(null, 204);
    }
}
