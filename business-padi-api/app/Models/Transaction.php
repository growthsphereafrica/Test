<?php

namespace App\Models;

use App\Enums\TransactionType;
use App\Enums\TxCategory;
use App\Enums\TransactionSource;
use App\Traits\HasUuid;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Transaction extends Model
{
    use HasFactory, HasUuid;

    public $timestamps = false;

    protected $fillable = [
        'user_id',
        'type',
        'amount',
        'description',
        'category',
        'source',
        'raw_text',
        'created_at',
    ];

    protected function casts(): array
    {
        return [
            'type' => TransactionType::class,
            'category' => TxCategory::class,
            'source' => TransactionSource::class,
            'amount' => 'decimal:2',
            'created_at' => 'datetime',
        ];
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
