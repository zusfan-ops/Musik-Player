<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class StoreWaiterCall extends Model
{
    protected $fillable = [
        'store_id',
        'table_number',
        'call_type',
        'notes',
        'status',
    ];

    public function store(): BelongsTo
    {
        return $this->belongsTo(Store::class);
    }
}
