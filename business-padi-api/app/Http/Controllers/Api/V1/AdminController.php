<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Admin\AssignRoleRequest;
use App\Http\Requests\Admin\ExportTransactionsRequest;
use App\Http\Resources\InventoryItemResource;
use App\Http\Resources\StockMoveResource;
use App\Http\Resources\TransactionResource;
use App\Http\Resources\UserResource;
use App\Models\InventoryItem;
use App\Models\StockMove;
use App\Models\Transaction;
use App\Models\User;
use App\Models\UserRole;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Response;
use OpenApi\Attributes as OA;

class AdminController extends Controller
{
    use ApiResponse;

    #[OA\Get(
        path: "/api/admin/users",
        tags: ["Admin"],
        summary: "List all users",
        description: "Returns a paginated list of all users with their profiles (admin only)",
        security: [["sanctum"]],
        parameters: [
            new OA\Parameter(name: "per_page", in: "query", description: "Number of results per page", schema: new OA\Schema(type: "integer", default: 25)),
        ],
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
            new OA\Response(response: 403, description: "Forbidden", content: new OA\JsonContent(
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
    public function users(Request $request): JsonResponse
    {
        try {
            $users = User::with('profile')
                ->orderByDesc('created_at')
                ->paginate($request->input('per_page', 25));

            return $this->paginated($users, UserResource::class);
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch users: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Get(
        path: "/api/admin/transactions",
        tags: ["Admin"],
        summary: "List all transactions",
        description: "Returns a paginated list of all transactions with optional filters (admin only)",
        security: [["sanctum"]],
        parameters: [
            new OA\Parameter(name: "per_page", in: "query", description: "Number of results per page", schema: new OA\Schema(type: "integer", default: 25)),
            new OA\Parameter(name: "type", in: "query", description: "Filter by transaction type", schema: new OA\Schema(type: "string")),
            new OA\Parameter(name: "from", in: "query", description: "Filter transactions from this date", schema: new OA\Schema(type: "string", format: "date-time")),
            new OA\Parameter(name: "to", in: "query", description: "Filter transactions up to this date", schema: new OA\Schema(type: "string", format: "date-time")),
        ],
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
            new OA\Response(response: 403, description: "Forbidden", content: new OA\JsonContent(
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
    public function transactions(Request $request): JsonResponse
    {
        try {
            $query = Transaction::with('user');

            if ($request->filled('type')) {
                $query->where('type', $request->type);
            }

            if ($request->filled('from')) {
                $query->where('created_at', '>=', $request->from);
            }

            if ($request->filled('to')) {
                $query->where('created_at', '<=', $request->to);
            }

            $transactions = $query->orderByDesc('created_at')
                ->paginate($request->input('per_page', 25));

            return $this->paginated($transactions, TransactionResource::class);
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch transactions: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Get(
        path: "/api/admin/inventory",
        tags: ["Admin"],
        summary: "List all inventory items",
        description: "Returns a paginated list of all inventory items across users (admin only)",
        security: [["sanctum"]],
        parameters: [
            new OA\Parameter(name: "per_page", in: "query", description: "Number of results per page", schema: new OA\Schema(type: "integer", default: 25)),
        ],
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
            new OA\Response(response: 403, description: "Forbidden", content: new OA\JsonContent(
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
    public function inventory(Request $request): JsonResponse
    {
        try {
            $items = InventoryItem::with('user')
                ->orderBy('name')
                ->paginate($request->input('per_page', 25));

            return $this->paginated($items, InventoryItemResource::class);
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch inventory: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Get(
        path: "/api/admin/stock-moves",
        tags: ["Admin"],
        summary: "List all stock moves",
        description: "Returns a paginated list of all stock moves across users (admin only)",
        security: [["sanctum"]],
        parameters: [
            new OA\Parameter(name: "per_page", in: "query", description: "Number of results per page", schema: new OA\Schema(type: "integer", default: 25)),
        ],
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
            new OA\Response(response: 403, description: "Forbidden", content: new OA\JsonContent(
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
    public function stockMoves(Request $request): JsonResponse
    {
        try {
            $moves = StockMove::with('item', 'user')
                ->orderByDesc('created_at')
                ->paginate($request->input('per_page', 25));

            return $this->paginated($moves, StockMoveResource::class);
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch stock moves: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Get(
        path: "/api/admin/export/transactions",
        tags: ["Admin"],
        summary: "Export transactions as CSV",
        description: "Downloads a CSV file of all transactions with optional date and type filters (admin only)",
        security: [["sanctum"]],
        parameters: [
            new OA\Parameter(name: "from", in: "query", description: "Filter transactions from this date", schema: new OA\Schema(type: "string", format: "date-time")),
            new OA\Parameter(name: "to", in: "query", description: "Filter transactions up to this date", schema: new OA\Schema(type: "string", format: "date-time")),
            new OA\Parameter(name: "type", in: "query", description: "Filter by transaction type", schema: new OA\Schema(type: "string")),
        ],
        responses: [
            new OA\Response(response: 200, description: "CSV file download", content: new OA\MediaType(
                mediaType: "text/csv",
                schema: new OA\Schema(type: "string", format: "binary")
            )),
            new OA\Response(response: 401, description: "Unauthenticated", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: false),
                    new OA\Property(property: "message", type: "string"),
                ]
            )),
            new OA\Response(response: 403, description: "Forbidden", content: new OA\JsonContent(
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
                    new OA\Property(property: "error", type: "object", properties: [
                        new OA\Property(property: "message", type: "string"),
                    ]),
                ]
            )),
        ]
    )]
    public function exportTransactions(ExportTransactionsRequest $request): Response
    {
        try {
            $query = Transaction::with('user');

            if ($request->filled('from')) {
                $query->where('created_at', '>=', $request->from);
            }

            if ($request->filled('to')) {
                $query->where('created_at', '<=', $request->to);
            }

            if ($request->filled('type')) {
                $query->where('type', $request->type);
            }

            $transactions = $query->orderByDesc('created_at')->get();

            $headers = [
                'Content-Type' => 'text/csv',
                'Content-Disposition' => 'attachment; filename="transactions_' . now()->format('Y-m-d_His') . '.csv"',
            ];

            $callback = function () use ($transactions) {
                $file = fopen('php://output', 'w');

                fputcsv($file, ['ID', 'User', 'Type', 'Amount', 'Description', 'Category', 'Source', 'Created At']);

                foreach ($transactions as $tx) {
                    fputcsv($file, [
                        $tx->id,
                        $tx->user->name ?? $tx->user->phone,
                        $tx->type->value,
                        $tx->amount,
                        $tx->description,
                        $tx->category?->value,
                        $tx->source?->value,
                        $tx->created_at->toIso8601String(),
                    ]);
                }

                fclose($file);
            };

            return Response::stream($callback, 200, $headers);
        } catch (\Throwable $e) {
            return response()->json([
                'success' => false,
                'error' => ['message' => 'Export failed: ' . $e->getMessage()],
            ], 500);
        }
    }

    #[OA\Get(
        path: "/api/admin/export/inventory",
        tags: ["Admin"],
        summary: "Export inventory as CSV",
        description: "Downloads a CSV file of all inventory items with stock values (admin only)",
        security: [["sanctum"]],
        responses: [
            new OA\Response(response: 200, description: "CSV file download", content: new OA\MediaType(
                mediaType: "text/csv",
                schema: new OA\Schema(type: "string", format: "binary")
            )),
            new OA\Response(response: 401, description: "Unauthenticated", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: false),
                    new OA\Property(property: "message", type: "string"),
                ]
            )),
            new OA\Response(response: 403, description: "Forbidden", content: new OA\JsonContent(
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
                    new OA\Property(property: "error", type: "object", properties: [
                        new OA\Property(property: "message", type: "string"),
                    ]),
                ]
            )),
        ]
    )]
    public function exportInventory(Request $request): Response
    {
        try {
            $items = InventoryItem::with('user', 'stockMoves')->orderBy('name')->get();

            $headers = [
                'Content-Type' => 'text/csv',
                'Content-Disposition' => 'attachment; filename="inventory_' . now()->format('Y-m-d_His') . '.csv"',
            ];

            $callback = function () use ($items) {
                $file = fopen('php://output', 'w');

                fputcsv($file, ['ID', 'User', 'Item Name', 'Unit', 'Cost/Unit', 'Current Stock', 'Stock Value', 'Created At']);

                foreach ($items as $item) {
                    $stock = $item->currentStock();
                    $value = round($stock * (float) ($item->cost_per_unit ?? 0), 2);

                    fputcsv($file, [
                        $item->id,
                        $item->user->name ?? $item->user->phone,
                        $item->name,
                        $item->unit,
                        $item->cost_per_unit,
                        $stock,
                        $value,
                        $item->created_at->toIso8601String(),
                    ]);
                }

                fclose($file);
            };

            return Response::stream($callback, 200, $headers);
        } catch (\Throwable $e) {
            return response()->json([
                'success' => false,
                'error' => ['message' => 'Export failed: ' . $e->getMessage()],
            ], 500);
        }
    }

    #[OA\Post(
        path: "/api/admin/roles",
        tags: ["Admin"],
        summary: "Assign a role to a user",
        description: "Assigns a role to a specified user. Returns success if the user already has the role (admin only)",
        security: [["sanctum"]],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                required: ["user_id", "role"],
                properties: [
                    new OA\Property(property: "user_id", type: "string", format: "uuid", description: "User ID to assign the role to"),
                    new OA\Property(property: "role", type: "string", description: "Role name to assign"),
                ]
            )
        ),
        responses: [
            new OA\Response(response: 200, description: "Role assigned successfully", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: true),
                    new OA\Property(property: "message", type: "string", example: "Role assigned successfully"),
                    new OA\Property(property: "data", type: "string", nullable: true),
                ]
            )),
            new OA\Response(response: 401, description: "Unauthenticated", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: false),
                    new OA\Property(property: "message", type: "string"),
                ]
            )),
            new OA\Response(response: 403, description: "Forbidden", content: new OA\JsonContent(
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
    public function assignRole(AssignRoleRequest $request): JsonResponse
    {
        try {
            $existingRole = UserRole::where('user_id', $request->user_id)
                ->where('role', $request->role)
                ->first();

            if ($existingRole) {
                return $this->success(null, 'User already has this role');
            }

            UserRole::create([
                'user_id' => $request->user_id,
                'role' => $request->role,
            ]);

            return $this->success(null, 'Role assigned successfully');
        } catch (\Throwable $e) {
            return $this->error('Failed to assign role: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Get(
        path: "/api/admin/stats",
        tags: ["Admin"],
        summary: "Get platform statistics",
        description: "Returns aggregate statistics including user count, transaction totals, revenue, costs, and inventory value (admin only)",
        security: [["sanctum"]],
        responses: [
            new OA\Response(response: 200, description: "Success", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: true),
                    new OA\Property(property: "message", type: "string", example: "Success"),
                    new OA\Property(property: "data", type: "object", properties: [
                        new OA\Property(property: "total_users", type: "integer", example: 150),
                        new OA\Property(property: "total_transactions", type: "integer", example: 3420),
                        new OA\Property(property: "total_revenue", type: "number", format: "float", example: 45000.00),
                        new OA\Property(property: "total_costs", type: "number", format: "float", example: 12000.00),
                        new OA\Property(property: "profit", type: "number", format: "float", example: 33000.00),
                        new OA\Property(property: "total_inventory_items", type: "integer", example: 85),
                        new OA\Property(property: "total_inventory_value", type: "number", format: "float", example: 8750.50),
                    ]),
                ]
            )),
            new OA\Response(response: 401, description: "Unauthenticated", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: false),
                    new OA\Property(property: "message", type: "string"),
                ]
            )),
            new OA\Response(response: 403, description: "Forbidden", content: new OA\JsonContent(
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
    public function stats(Request $request): JsonResponse
    {
        try {
            $totalUsers = User::count();
            $totalTransactions = Transaction::count();
            $totalRevenue = Transaction::where('type', 'sale')->sum('amount');
            $totalCosts = Transaction::where('type', 'cost')->sum('amount');
            $totalInventoryItems = InventoryItem::count();
            $totalStockValue = InventoryItem::get()->reduce(function ($carry, $item) {
                return $carry + ($item->currentStock() * (float) ($item->cost_per_unit ?? 0));
            }, 0);

            return $this->success([
                'total_users' => $totalUsers,
                'total_transactions' => $totalTransactions,
                'total_revenue' => (float) $totalRevenue,
                'total_costs' => (float) $totalCosts,
                'profit' => round((float) $totalRevenue - (float) $totalCosts, 2),
                'total_inventory_items' => $totalInventoryItems,
                'total_inventory_value' => round($totalStockValue, 2),
            ]);
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch stats: ' . $e->getMessage(), 500);
        }
    }
}
