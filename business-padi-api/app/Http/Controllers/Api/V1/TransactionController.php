<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\TransactionType;
use App\Http\Controllers\Controller;
use App\Http\Requests\Transaction\StoreTransactionRequest;
use App\Http\Requests\Transaction\BulkStoreTransactionRequest;
use App\Http\Resources\TransactionResource;
use App\Models\Transaction;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use OpenApi\Attributes as OA;

class TransactionController extends Controller
{
    use ApiResponse;

    #[OA\Get(
        path: '/api/transactions',
        tags: ['Transactions'],
        summary: 'List transactions with filtering and pagination',
        security: [['sanctum' => []]],
        parameters: [
            new OA\Parameter(name: 'type', in: 'query', schema: new OA\Schema(type: 'string', enum: ['sale', 'cost']), description: 'Filter by transaction type'),
            new OA\Parameter(name: 'category', in: 'query', schema: new OA\Schema(type: 'string'), description: 'Filter by category'),
            new OA\Parameter(name: 'from', in: 'query', schema: new OA\Schema(type: 'string', format: 'date'), description: 'Start date (YYYY-MM-DD)'),
            new OA\Parameter(name: 'to', in: 'query', schema: new OA\Schema(type: 'string', format: 'date'), description: 'End date (YYYY-MM-DD)'),
            new OA\Parameter(name: 'period', in: 'query', schema: new OA\Schema(type: 'string', enum: ['month', 'year']), description: 'Filter by period'),
            new OA\Parameter(name: 'per_page', in: 'query', schema: new OA\Schema(type: 'integer', default: 25), description: 'Items per page'),
            new OA\Parameter(name: 'page', in: 'query', schema: new OA\Schema(type: 'integer', default: 1), description: 'Page number'),
        ],
        responses: [
            new OA\Response(
                response: 200,
                description: 'Paginated list of transactions',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'success', type: 'boolean', example: true),
                        new OA\Property(property: 'message', type: 'string', example: 'Success'),
                        new OA\Property(
                            property: 'data',
                            type: 'array',
                            items: new OA\Items(
                                properties: [
                                    new OA\Property(property: 'id', type: 'string', format: 'uuid'),
                                    new OA\Property(property: 'user_id', type: 'string', format: 'uuid'),
                                    new OA\Property(property: 'type', type: 'string', enum: ['sale', 'cost']),
                                    new OA\Property(property: 'amount', type: 'number'),
                                    new OA\Property(property: 'description', type: 'string', nullable: true),
                                    new OA\Property(property: 'category', type: 'string'),
                                    new OA\Property(property: 'source', type: 'string'),
                                    new OA\Property(property: 'raw_text', type: 'string', nullable: true),
                                    new OA\Property(property: 'created_at', type: 'string', format: 'date-time'),
                                ]
                            )
                        ),
                        new OA\Property(
                            property: 'meta',
                            properties: [
                                new OA\Property(property: 'current_page', type: 'integer'),
                                new OA\Property(property: 'per_page', type: 'integer'),
                                new OA\Property(property: 'total', type: 'integer'),
                                new OA\Property(property: 'last_page', type: 'integer'),
                            ]
                        ),
                    ]
                )
            ),
            new OA\Response(response: 401, description: 'Unauthenticated'),
            new OA\Response(response: 500, description: 'Server error'),
        ]
    )]
    public function index(Request $request): JsonResponse
    {
        try {
            $query = $request->user()->transactions();

            if ($request->filled('type')) {
                $query->where('type', $request->type);
            }

            if ($request->filled('category')) {
                $query->where('category', $request->category);
            }

            if ($request->filled('from')) {
                $query->where('created_at', '>=', $request->from);
            }

            if ($request->filled('to')) {
                $query->where('created_at', '<=', $request->to);
            }

            if ($request->filled('period')) {
                match ($request->period) {
                    'month' => $query->whereMonth('created_at', now()->month)
                        ->whereYear('created_at', now()->year),
                    'year' => $query->whereYear('created_at', now()->year),
                    default => null,
                };
            }

            $paginator = $query->orderByDesc('created_at')
                ->paginate($request->input('per_page', 25));

            return $this->paginated($paginator, TransactionResource::class);
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch transactions: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Post(
        path: '/api/transactions',
        tags: ['Transactions'],
        summary: 'Create a new transaction',
        security: [['sanctum' => []]],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                required: ['type', 'amount'],
                properties: [
                    new OA\Property(property: 'type', type: 'string', enum: ['sale', 'cost'], description: 'Transaction type'),
                    new OA\Property(property: 'amount', type: 'number', format: 'float', minimum: 0.01, description: 'Transaction amount'),
                    new OA\Property(property: 'description', type: 'string', maxLength: 500, nullable: true, description: 'Transaction description'),
                    new OA\Property(property: 'category', type: 'string', nullable: true, description: 'Transaction category'),
                    new OA\Property(property: 'source', type: 'string', nullable: true, description: 'Transaction source (manual, sms, etc.)'),
                    new OA\Property(property: 'raw_text', type: 'string', maxLength: 1000, nullable: true, description: 'Raw text from which the transaction was parsed'),
                    new OA\Property(property: 'created_at', type: 'string', format: 'date', nullable: true, description: 'Custom date (YYYY-MM-DD)'),
                ]
            )
        ),
        responses: [
            new OA\Response(
                response: 201,
                description: 'Transaction created successfully',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'success', type: 'boolean', example: true),
                        new OA\Property(property: 'message', type: 'string', example: 'Transaction created successfully'),
                        new OA\Property(
                            property: 'data',
                            properties: [
                                new OA\Property(property: 'id', type: 'string', format: 'uuid'),
                                new OA\Property(property: 'user_id', type: 'string', format: 'uuid'),
                                new OA\Property(property: 'type', type: 'string', enum: ['sale', 'cost']),
                                new OA\Property(property: 'amount', type: 'number'),
                                new OA\Property(property: 'description', type: 'string', nullable: true),
                                new OA\Property(property: 'category', type: 'string'),
                                new OA\Property(property: 'source', type: 'string'),
                                new OA\Property(property: 'raw_text', type: 'string', nullable: true),
                                new OA\Property(property: 'created_at', type: 'string', format: 'date-time'),
                            ]
                        ),
                    ]
                )
            ),
            new OA\Response(
                response: 422,
                description: 'Validation error',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'message', type: 'string', example: 'The given data was invalid.'),
                        new OA\Property(
                            property: 'errors',
                            type: 'object',
                            additionalProperties: new OA\AdditionalProperties(
                                type: 'array',
                                items: new OA\Items(type: 'string')
                            )
                        ),
                    ]
                )
            ),
            new OA\Response(response: 401, description: 'Unauthenticated'),
            new OA\Response(response: 500, description: 'Server error'),
        ]
    )]
    public function store(StoreTransactionRequest $request): JsonResponse
    {
        try {
            $transaction = $request->user()->transactions()->create(
                $request->validated() + ['source' => $request->input('source', 'manual')]
            );

            return $this->success(
                new TransactionResource($transaction),
                'Transaction created successfully',
                201
            );
        } catch (\Throwable $e) {
            return $this->error('Failed to create transaction: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Post(
        path: '/api/transactions/bulk',
        tags: ['Transactions'],
        summary: 'Bulk create transactions',
        security: [['sanctum' => []]],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                required: ['transactions'],
                properties: [
                    new OA\Property(
                        property: 'transactions',
                        type: 'array',
                        minItems: 1,
                        maxItems: 100,
                        items: new OA\Items(
                            required: ['type', 'amount'],
                            properties: [
                                new OA\Property(property: 'type', type: 'string', enum: ['sale', 'cost'], description: 'Transaction type'),
                                new OA\Property(property: 'amount', type: 'number', format: 'float', minimum: 0.01, description: 'Transaction amount'),
                                new OA\Property(property: 'description', type: 'string', maxLength: 500, nullable: true, description: 'Transaction description'),
                                new OA\Property(property: 'category', type: 'string', nullable: true, description: 'Transaction category'),
                                new OA\Property(property: 'source', type: 'string', nullable: true, description: 'Transaction source'),
                                new OA\Property(property: 'raw_text', type: 'string', maxLength: 1000, nullable: true, description: 'Raw text'),
                                new OA\Property(property: 'created_at', type: 'string', format: 'date', nullable: true, description: 'Custom date'),
                            ]
                        )
                    ),
                ]
            )
        ),
        responses: [
            new OA\Response(
                response: 201,
                description: 'Transactions created successfully',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'success', type: 'boolean', example: true),
                        new OA\Property(property: 'message', type: 'string', example: '5 transactions created successfully'),
                        new OA\Property(
                            property: 'data',
                            type: 'array',
                            items: new OA\Items(
                                properties: [
                                    new OA\Property(property: 'id', type: 'string', format: 'uuid'),
                                    new OA\Property(property: 'user_id', type: 'string', format: 'uuid'),
                                    new OA\Property(property: 'type', type: 'string', enum: ['sale', 'cost']),
                                    new OA\Property(property: 'amount', type: 'number'),
                                    new OA\Property(property: 'description', type: 'string', nullable: true),
                                    new OA\Property(property: 'category', type: 'string'),
                                    new OA\Property(property: 'source', type: 'string'),
                                    new OA\Property(property: 'raw_text', type: 'string', nullable: true),
                                    new OA\Property(property: 'created_at', type: 'string', format: 'date-time'),
                                ]
                            )
                        ),
                    ]
                )
            ),
            new OA\Response(
                response: 422,
                description: 'Validation error',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'message', type: 'string', example: 'The given data was invalid.'),
                        new OA\Property(
                            property: 'errors',
                            type: 'object',
                            additionalProperties: new OA\AdditionalProperties(
                                type: 'array',
                                items: new OA\Items(type: 'string')
                            )
                        ),
                    ]
                )
            ),
            new OA\Response(response: 401, description: 'Unauthenticated'),
            new OA\Response(response: 500, description: 'Server error'),
        ]
    )]
    public function bulkStore(BulkStoreTransactionRequest $request): JsonResponse
    {
        try {
            $user = $request->user();
            $transactions = [];

            DB::transaction(function () use ($request, &$transactions) {
                foreach ($request->validated('transactions') as $txData) {
                    $transactions[] = Transaction::create([
                        'user_id' => $request->user()->id,
                        'type' => $txData['type'],
                        'amount' => $txData['amount'],
                        'description' => $txData['description'] ?? null,
                        'category' => $txData['category'] ?? 'other',
                        'source' => $txData['source'] ?? 'manual',
                        'raw_text' => $txData['raw_text'] ?? null,
                        'created_at' => $txData['created_at'] ?? now(),
                    ]);
                }
            });

            return $this->success(
                TransactionResource::collection($transactions),
                count($transactions) . ' transactions created successfully',
                201
            );
        } catch (\Throwable $e) {
            return $this->error('Failed to create transactions: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Get(
        path: '/api/transactions/{id}',
        tags: ['Transactions'],
        summary: 'Get a single transaction by ID',
        security: [['sanctum' => []]],
        parameters: [
            new OA\Parameter(name: 'id', in: 'path', required: true, schema: new OA\Schema(type: 'string', format: 'uuid'), description: 'Transaction ID'),
        ],
        responses: [
            new OA\Response(
                response: 200,
                description: 'Transaction details',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'success', type: 'boolean', example: true),
                        new OA\Property(property: 'message', type: 'string', example: 'Success'),
                        new OA\Property(
                            property: 'data',
                            properties: [
                                new OA\Property(property: 'id', type: 'string', format: 'uuid'),
                                new OA\Property(property: 'user_id', type: 'string', format: 'uuid'),
                                new OA\Property(property: 'type', type: 'string', enum: ['sale', 'cost']),
                                new OA\Property(property: 'amount', type: 'number'),
                                new OA\Property(property: 'description', type: 'string', nullable: true),
                                new OA\Property(property: 'category', type: 'string'),
                                new OA\Property(property: 'source', type: 'string'),
                                new OA\Property(property: 'raw_text', type: 'string', nullable: true),
                                new OA\Property(property: 'created_at', type: 'string', format: 'date-time'),
                            ]
                        ),
                    ]
                )
            ),
            new OA\Response(response: 401, description: 'Unauthenticated'),
            new OA\Response(response: 404, description: 'Transaction not found'),
            new OA\Response(response: 500, description: 'Server error'),
        ]
    )]
    public function show(Request $request, string $id): JsonResponse
    {
        try {
            $query = Transaction::where('id', $id);

            if (!$request->user()->isAdmin()) {
                $query->where('user_id', $request->user()->id);
            }

            $transaction = $query->first();

            if (!$transaction) {
                return $this->error('Transaction not found', 404);
            }

            return $this->success(new TransactionResource($transaction));
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch transaction: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Delete(
        path: '/api/transactions/{id}',
        tags: ['Transactions'],
        summary: 'Delete a single transaction',
        security: [['sanctum' => []]],
        parameters: [
            new OA\Parameter(name: 'id', in: 'path', required: true, schema: new OA\Schema(type: 'string', format: 'uuid'), description: 'Transaction ID'),
        ],
        responses: [
            new OA\Response(response: 204, description: 'Transaction deleted successfully'),
            new OA\Response(response: 401, description: 'Unauthenticated'),
            new OA\Response(response: 404, description: 'Transaction not found'),
            new OA\Response(response: 500, description: 'Server error'),
        ]
    )]
    public function destroy(Request $request, string $id): JsonResponse
    {
        try {
            $query = Transaction::where('id', $id);

            if (!$request->user()->isAdmin()) {
                $query->where('user_id', $request->user()->id);
            }

            $transaction = $query->first();

            if (!$transaction) {
                return $this->error('Transaction not found', 404);
            }

            $transaction->delete();

            return $this->noContent();
        } catch (\Throwable $e) {
            return $this->error('Failed to delete transaction: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Get(
        path: '/api/transactions/summary',
        tags: ['Transactions'],
        summary: 'Get sales, costs and profit summary',
        security: [['sanctum' => []]],
        parameters: [
            new OA\Parameter(name: 'from', in: 'query', schema: new OA\Schema(type: 'string', format: 'date'), description: 'Start date (YYYY-MM-DD)'),
            new OA\Parameter(name: 'to', in: 'query', schema: new OA\Schema(type: 'string', format: 'date'), description: 'End date (YYYY-MM-DD)'),
            new OA\Parameter(name: 'period', in: 'query', schema: new OA\Schema(type: 'string', enum: ['month', 'year']), description: 'Filter by period'),
        ],
        responses: [
            new OA\Response(
                response: 200,
                description: 'Summary data',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'success', type: 'boolean', example: true),
                        new OA\Property(property: 'message', type: 'string', example: 'Success'),
                        new OA\Property(
                            property: 'data',
                            properties: [
                                new OA\Property(property: 'sales', type: 'number'),
                                new OA\Property(property: 'costs', type: 'number'),
                                new OA\Property(property: 'profit', type: 'number'),
                            ]
                        ),
                    ]
                )
            ),
            new OA\Response(response: 401, description: 'Unauthenticated'),
            new OA\Response(response: 500, description: 'Server error'),
        ]
    )]
    public function summary(Request $request): JsonResponse
    {
        try {
            $query = $request->user()->transactions();

            if ($request->filled('from')) {
                $query->where('created_at', '>=', $request->from);
            }

            if ($request->filled('to')) {
                $query->where('created_at', '<=', $request->to);
            }

            if ($request->filled('period')) {
                match ($request->period) {
                    'month' => $query->whereMonth('created_at', now()->month)
                        ->whereYear('created_at', now()->year),
                    'year' => $query->whereYear('created_at', now()->year),
                    default => null,
                };
            }

            $sales = (clone $query)->where('type', TransactionType::Sale)->sum('amount');
            $costs = (clone $query)->where('type', TransactionType::Cost)->sum('amount');

            return $this->success([
                'sales' => (float) $sales,
                'costs' => (float) $costs,
                'profit' => round((float) $sales - (float) $costs, 2),
            ]);
        } catch (\Throwable $e) {
            return $this->error('Failed to compute summary: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Get(
        path: '/api/transactions/daily',
        tags: ['Transactions'],
        summary: 'Get today\'s transactions',
        security: [['sanctum' => []]],
        responses: [
            new OA\Response(
                response: 200,
                description: 'Today\'s transactions',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'success', type: 'boolean', example: true),
                        new OA\Property(property: 'message', type: 'string', example: 'Success'),
                        new OA\Property(
                            property: 'data',
                            type: 'array',
                            items: new OA\Items(
                                properties: [
                                    new OA\Property(property: 'id', type: 'string', format: 'uuid'),
                                    new OA\Property(property: 'user_id', type: 'string', format: 'uuid'),
                                    new OA\Property(property: 'type', type: 'string', enum: ['sale', 'cost']),
                                    new OA\Property(property: 'amount', type: 'number'),
                                    new OA\Property(property: 'description', type: 'string', nullable: true),
                                    new OA\Property(property: 'category', type: 'string'),
                                    new OA\Property(property: 'source', type: 'string'),
                                    new OA\Property(property: 'raw_text', type: 'string', nullable: true),
                                    new OA\Property(property: 'created_at', type: 'string', format: 'date-time'),
                                ]
                            )
                        ),
                    ]
                )
            ),
            new OA\Response(response: 401, description: 'Unauthenticated'),
            new OA\Response(response: 500, description: 'Server error'),
        ]
    )]
    public function daily(Request $request): JsonResponse
    {
        try {
            $transactions = $request->user()->transactions()
                ->whereDate('created_at', Carbon::today())
                ->orderByDesc('created_at')
                ->get();

            return $this->success(TransactionResource::collection($transactions));
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch daily transactions: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Delete(
        path: '/api/transactions',
        tags: ['Transactions'],
        summary: 'Delete all transactions for the authenticated user',
        security: [['sanctum' => []]],
        responses: [
            new OA\Response(response: 204, description: 'All transactions cleared'),
            new OA\Response(response: 401, description: 'Unauthenticated'),
            new OA\Response(response: 500, description: 'Server error'),
        ]
    )]
    public function clearAll(Request $request): JsonResponse
    {
        try {
            $request->user()->transactions()->delete();

            return $this->noContent();
        } catch (\Throwable $e) {
            return $this->error('Failed to clear transactions: ' . $e->getMessage(), 500);
        }
    }
}
