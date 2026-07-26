<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (DB::getDriverName() === 'pgsql') {
            DB::unprepared("CREATE SEQUENCE IF NOT EXISTS public.user_code_seq START 100001");
        }

        Schema::create('profiles', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->unique()->constrained()->cascadeOnDelete();
            $table->string('phone', 20)->nullable();
            $table->string('momo', 20)->nullable();
            $table->string('referral_code', 20)->nullable()->unique();
            $table->string('user_code', 20)->unique();
            $table->enum('language_pref', ['twi', 'en', 'both'])->default('both');
            $table->boolean('sound_enabled')->default(true);
            $table->enum('speaker_gender', ['female', 'male'])->default('female');
            $table->decimal('speech_rate', 3, 1)->default(1.0);
            $table->decimal('speech_pitch', 3, 1)->default(1.0);
            $table->string('avatar_url', 500)->nullable();
            $table->timestamps();
        });

        if (DB::getDriverName() === 'pgsql') {
            DB::unprepared("
                CREATE TRIGGER profiles_updated
                BEFORE UPDATE ON public.profiles
                FOR EACH ROW EXECUTE FUNCTION public.set_updated_at()
            ");
        }
    }

    public function down(): void
    {
        if (DB::getDriverName() === 'pgsql') {
            DB::unprepared("DROP TRIGGER IF EXISTS profiles_updated ON public.profiles");
        }
        Schema::dropIfExists('profiles');
        if (DB::getDriverName() === 'pgsql') {
            DB::unprepared("DROP SEQUENCE IF EXISTS public.user_code_seq");
        }
    }
};
