<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Inventory\StoreStockMoveRequest;
use App\Http\Requests\Inventory\UpsertItemRequest;
use App\Http\Resources\InventoryItemResource;
use App\Http\Resources\StockMoveResource;
use App\Models\InventoryItem;
use App\Models\StockMove;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use OpenApi\Attributes as OA;

class InventoryController extends Controller
{
    use ApiResponse;

    #[OA\Get(
        path: "/api/inventory",
        tags: ["Inventory"],
        summary: "List all inventory items",
        description: "Returns a list of inventory items for the authenticated user",
        security: [["sanctum"]],
        parameters: [
            new OA\Parameter(name: "since", in: "query", description: "Filter items created after this timestamp", schema: new OA\Schema(type: "string", format: "date-time")),
        ],
        responses: [
            new OA\Response(response: 200, description: "Success", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: true),
                    new OA\Property(property: "message", type: "string", example: "Success"),
                    new OA\Property(property: "data", type: "array", items: new OA\Items(type: "object", description: "Inventory item")),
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
    public function index(Request $request): JsonResponse
    {
        try {
            $query = $request->user()->inventoryItems();

            if ($request->filled('since')) {
                $query->where('created_at', '>', $request->since);
            }

            $items = $query->orderBy('name')->get();

            return $this->success(InventoryItemResource::collection($items));
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch inventory: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Post(
        path: "/api/inventory",
        tags: ["Inventory"],
        summary: "Create or update an inventory item",
        description: "Creates a new inventory item or updates an existing one if a duplicate name is found",
        security: [["sanctum"]],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                required: ["name"],
                properties: [
                    new OA\Property(property: "name", type: "string", maxLength: 255, example: "Widget A"),
                    new OA\Property(property: "unit", type: "string", maxLength: 50, example: "pcs"),
                    new OA\Property(property: "cost_per_unit", type: "number", format: "float", example: 9.99),
                ]
            )
        ),
        responses: [
            new OA\Response(response: 200, description: "Item updated successfully", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: true),
                    new OA\Property(property: "message", type: "string", example: "Item updated successfully"),
                    new OA\Property(property: "data", type: "object", description: "Inventory item"),
                ]
            )),
            new OA\Response(response: 201, description: "Item created successfully", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: true),
                    new OA\Property(property: "message", type: "string", example: "Item created successfully"),
                    new OA\Property(property: "data", type: "object", description: "Inventory item"),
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
    public function store(UpsertItemRequest $request): JsonResponse
    {
        try {
            $user = $request->user();

            $existingItem = InventoryItem::where('user_id', $user->id)
                ->whereRaw('LOWER(name) = ?', [strtolower($request->name)])
                ->first();

            if ($existingItem) {
                $existingItem->update($request->validated());

                return $this->success(
                    new InventoryItemResource($existingItem->fresh()),
                    'Item updated successfully'
                );
            }

            $item = $user->inventoryItems()->create($request->validated());

            return $this->success(
                new InventoryItemResource($item),
                'Item created successfully',
                201
            );
        } catch (\Throwable $e) {
            return $this->error('Failed to create/update item: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Put(
        path: "/api/inventory/{id}",
        tags: ["Inventory"],
        summary: "Update an inventory item",
        description: "Updates an existing inventory item by ID",
        security: [["sanctum"]],
        parameters: [
            new OA\Parameter(name: "id", in: "path", required: true, description: "Inventory item ID", schema: new OA\Schema(type: "string", format: "uuid")),
        ],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                properties: [
                    new OA\Property(property: "name", type: "string", maxLength: 255, example: "Widget A"),
                    new OA\Property(property: "unit", type: "string", maxLength: 50, example: "pcs"),
                    new OA\Property(property: "cost_per_unit", type: "number", format: "float", example: 9.99),
                ]
            )
        ),
        responses: [
            new OA\Response(response: 200, description: "Item updated successfully", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: true),
                    new OA\Property(property: "message", type: "string", example: "Item updated successfully"),
                    new OA\Property(property: "data", type: "object", description: "Inventory item"),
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
            new OA\Response(response: 404, description: "Item not found", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: false),
                    new OA\Property(property: "message", type: "string", example: "Inventory item not found"),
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
    public function update(Request $request, string $id): JsonResponse
    {
        try {
            $item = $request->user()->inventoryItems()->where('id', $id)->first();

            if (!$item) {
                return $this->error('Inventory item not found', 404);
            }

            $item->update($request->validate([
                'name' => ['sometimes', 'string', 'max:255'],
                'unit' => ['sometimes', 'string', 'max:50'],
                'cost_per_unit' => ['sometimes', 'nullable', 'numeric', 'min:0'],
            ]));

            return $this->success(
                new InventoryItemResource($item->fresh()),
                'Item updated successfully'
            );
        } catch (\Throwable $e) {
            return $this->error('Failed to update item: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Delete(
        path: "/api/inventory/{id}",
        tags: ["Inventory"],
        summary: "Delete an inventory item",
        description: "Deletes an inventory item by ID",
        security: [["sanctum"]],
        parameters: [
            new OA\Parameter(name: "id", in: "path", required: true, description: "Inventory item ID", schema: new OA\Schema(type: "string", format: "uuid")),
        ],
        responses: [
            new OA\Response(response: 204, description: "Item deleted successfully"),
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
            new OA\Response(response: 404, description: "Item not found", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: false),
                    new OA\Property(property: "message", type: "string", example: "Inventory item not found"),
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
    public function destroy(Request $request, string $id): JsonResponse
    {
        try {
            $item = $request->user()->inventoryItems()->where('id', $id)->first();

            if (!$item) {
                return $this->error('Inventory item not found', 404);
            }

            $item->delete();

            return $this->noContent();
        } catch (\Throwable $e) {
            return $this->error('Failed to delete item: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Get(
        path: "/api/inventory/{itemId}/moves",
        tags: ["Inventory"],
        summary: "List stock moves for an item",
        description: "Returns paginated stock moves for a specific inventory item",
        security: [["sanctum"]],
        parameters: [
            new OA\Parameter(name: "itemId", in: "path", required: true, description: "Inventory item ID", schema: new OA\Schema(type: "string", format: "uuid")),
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
            new OA\Response(response: 404, description: "Item not found", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: false),
                    new OA\Property(property: "message", type: "string", example: "Inventory item not found"),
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
    public function moves(Request $request, string $itemId): JsonResponse
    {
        try {
            $item = $request->user()->inventoryItems()->where('id', $itemId)->first();

            if (!$item) {
                return $this->error('Inventory item not found', 404);
            }

            $moves = StockMove::where('item_id', $itemId)
                ->where('user_id', $request->user()->id)
                ->orderByDesc('created_at')
                ->paginate($request->input('per_page', 25));

            return $this->paginated($moves, StockMoveResource::class);
        } catch (\Throwable $e) {
            return $this->error('Failed to fetch stock moves: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Post(
        path: "/api/inventory/moves",
        tags: ["Inventory"],
        summary: "Record a stock move",
        description: "Records a stock movement (addition or reduction) for an inventory item",
        security: [["sanctum"]],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                required: ["item_id", "qty_delta"],
                properties: [
                    new OA\Property(property: "item_id", type: "string", format: "uuid", description: "Inventory item ID"),
                    new OA\Property(property: "qty_delta", type: "integer", description: "Quantity change (positive to add, negative to reduce)"),
                ]
            )
        ),
        responses: [
            new OA\Response(response: 201, description: "Stock move recorded successfully", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: true),
                    new OA\Property(property: "message", type: "string", example: "Stock move recorded successfully"),
                    new OA\Property(property: "data", type: "object", description: "Stock move"),
                ]
            )),
            new OA\Response(response: 401, description: "Unauthenticated", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: false),
                    new OA\Property(property: "message", type: "string"),
                ]
            )),
            new OA\Response(response: 404, description: "Item not found", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: false),
                    new OA\Property(property: "message", type: "string", example: "Inventory item not found"),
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
    public function storeMove(StoreStockMoveRequest $request): JsonResponse
    {
        try {
            $item = $request->user()->inventoryItems()
                ->where('id', $request->item_id)
                ->first();

            if (!$item) {
                return $this->error('Inventory item not found', 404);
            }

            $move = StockMove::create([
                'user_id' => $request->user()->id,
                'item_id' => $request->item_id,
                'qty_delta' => $request->qty_delta,
            ]);

            return $this->success(
                new StockMoveResource($move->load('item')),
                'Stock move recorded successfully',
                201
            );
        } catch (\Throwable $e) {
            return $this->error('Failed to record stock move: ' . $e->getMessage(), 500);
        }
    }

    #[OA\Get(
        path: "/api/inventory/totals",
        tags: ["Inventory"],
        summary: "Get inventory totals",
        description: "Returns total item count and total inventory value for the authenticated user",
        security: [["sanctum"]],
        responses: [
            new OA\Response(response: 200, description: "Success", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: true),
                    new OA\Property(property: "message", type: "string", example: "Success"),
                    new OA\Property(property: "data", type: "object", properties: [
                        new OA\Property(property: "total_items", type: "integer", example: 42),
                        new OA\Property(property: "total_value", type: "number", format: "float", example: 1234.56),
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
            new OA\Response(response: 500, description: "Server error", content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "success", type: "boolean", example: false),
                    new OA\Property(property: "message", type: "string"),
                ]
            )),
        ]
    )]
    public function totals(Request $request): JsonResponse
    {
        try {
            $items = $request->user()->inventoryItems()->get();

            $totalValue = 0;
            foreach ($items as $item) {
                $stock = $item->currentStock();
                $totalValue += $stock * (float) ($item->cost_per_unit ?? 0);
            }

            return $this->success([
                'total_items' => $items->count(),
                'total_value' => round($totalValue, 2),
            ]);
        } catch (\Throwable $e) {
            return $this->error('Failed to compute totals: ' . $e->getMessage(), 500);
        }
    }
}
