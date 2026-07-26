<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('subscriptions', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->unique()->constrained()->cascadeOnDelete();
            $table->enum('plan', ['free', 'paid'])->default('free')->notNull();
            $table->enum('billing_cycle', ['monthly', 'yearly'])->default('monthly')->notNull();
            $table->timestamp('trial_started_at')->useCurrent();
            $table->timestamp('paid_at')->nullable();
            $table->decimal('price_monthly', 12, 2)->default(200.00);
            $table->decimal('price_yearly', 12, 2)->default(2000.00);
            $table->string('payment_reference', 255)->nullable();
            $table->date('next_billing_date')->nullable();
            $table->timestamps();
        });

        if (DB::getDriverName() === 'pgsql') {
            DB::unprepared("
                CREATE TRIGGER subscriptions_updated
                BEFORE UPDATE ON public.subscriptions
                FOR EACH ROW EXECUTE FUNCTION public.set_updated_at()
            ");
        }
    }

    public function down(): void
    {
        if (DB::getDriverName() === 'pgsql') {
            DB::unprepared("DROP TRIGGER IF EXISTS subscriptions_updated ON public.subscriptions");
        }
        Schema::dropIfExists('subscriptions');
    }
};
