<?php

namespace App\Models;

use App\Enums\MediaKind;
use App\Traits\HasUuid;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Media extends Model
{
    use HasFactory, HasUuid;

    protected $fillable = [
        'user_id',
        'name',
        'path',
        'mime_type',
        'size',
        'kind',
    ];

    protected function casts(): array
    {
        return [
            'kind' => MediaKind::class,
            'size' => 'integer',
        ];
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
