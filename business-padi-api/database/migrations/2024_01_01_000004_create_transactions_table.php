<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('transactions', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->constrained()->cascadeOnDelete();
            $table->enum('type', ['sale', 'cost'])->notNull();
            $table->decimal('amount', 12, 2)->notNull();
            $table->text('description')->nullable();
            $table->enum('category', ['food', 'logistics', 'rent', 'utilities', 'inventory', 'other'])->default('other');
            $table->enum('source', ['voice', 'manual'])->default('manual');
            $table->text('raw_text')->nullable();
            $table->timestamp('created_at')->useCurrent();

            $table->index(['user_id', 'created_at'], 'tx_user_created_idx');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('transactions');
    }
};
