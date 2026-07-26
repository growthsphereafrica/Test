<?php

namespace App\Models;

use App\Traits\HasUuid;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class InventoryItem extends Model
{
    use HasFactory, HasUuid;

    public $timestamps = false;

    protected $fillable = [
        'user_id',
        'name',
        'unit',
        'cost_per_unit',
        'created_at',
    ];

    protected function casts(): array
    {
        return [
            'cost_per_unit' => 'decimal:2',
            'created_at' => 'datetime',
        ];
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function stockMoves()
    {
        return $this->hasMany(StockMove::class, 'item_id');
    }

    public function currentStock(): float
    {
        return (float) $this->stockMoves()->sum('qty_delta');
    }
}
