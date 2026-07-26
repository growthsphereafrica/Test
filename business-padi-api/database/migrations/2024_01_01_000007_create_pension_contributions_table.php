<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('pension_contributions', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->constrained()->cascadeOnDelete();
            $table->decimal('amount', 12, 2)->default(500.00)->notNull();
            $table->string('month_year', 7)->notNull(); // YYYY-MM
            $table->timestamp('created_at')->useCurrent();

            $table->unique(['user_id', 'month_year'], 'pension_user_month_idx');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('pension_contributions');
    }
};
