<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        if (DB::getDriverName() !== 'pgsql') {
            return;
        }

        DB::unprepared("
            CREATE OR REPLACE FUNCTION public.set_updated_at()
            RETURNS trigger LANGUAGE plpgsql AS \$\$
            BEGIN NEW.updated_at = now(); RETURN NEW; END;
            \$\$;
        ");
    }

    public function down(): void
    {
        if (DB::getDriverName() !== 'pgsql') {
            return;
        }

        DB::unprepared("DROP FUNCTION IF EXISTS public.set_updated_at()");
    }
};
