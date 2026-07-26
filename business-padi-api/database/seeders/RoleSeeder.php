<?php

namespace Database\Seeders;

use App\Enums\AppRole;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class RoleSeeder extends Seeder
{
    public function run(): void
    {
        $roles = [
            ['role' => AppRole::Admin->value],
            ['role' => AppRole::User->value],
        ];

        foreach ($roles as $role) {
            DB::table('user_roles')->updateOrInsert(
                ['role' => $role['role']],
                ['role' => $role['role']]
            );
        }
    }
}
