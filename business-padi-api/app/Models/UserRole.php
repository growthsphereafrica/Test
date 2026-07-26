<?php

namespace App\Models;

use App\Enums\AppRole;
use App\Traits\HasUuid;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class UserRole extends Model
{
    use HasFactory, HasUuid;

    public $timestamps = false;

    protected $fillable = [
        'user_id',
        'role',
    ];

    protected function casts(): array
    {
        return [
            'role' => AppRole::class,
        ];
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
