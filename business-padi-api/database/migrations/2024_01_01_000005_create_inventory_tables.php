<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('inventory_items', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->constrained()->cascadeOnDelete();
            $table->string('name', 255);
            $table->string('unit', 50)->default('pcs');
            $table->decimal('cost_per_unit', 12, 2)->nullable();
            $table->timestamp('created_at')->useCurrent();

            $table->unique(['user_id', 'name'], 'inv_user_name_idx');
        });

        Schema::create('stock_moves', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->constrained()->cascadeOnDelete();
            $table->foreignUuid('item_id')->constrained('inventory_items')->cascadeOnDelete();
            $table->decimal('qty_delta', 12, 2)->notNull();
            $table->timestamp('created_at')->useCurrent();

            $table->index(['user_id', 'item_id'], 'stock_user_item_idx');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('stock_moves');
        Schema::dropIfExists('inventory_items');
    }
};
