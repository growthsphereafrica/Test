<?php

namespace App\Traits;

use Illuminate\Database\Eloquent\Concerns\HasUuids;

trait HasUuid
{
    use HasUuids;

    public function newUniqueId(): string
    {
        return (string) \Illuminate\Support\Str::uuid();
    }

    protected function keyIsUuid(): bool
    {
        return true;
    }
}
