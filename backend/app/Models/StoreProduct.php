<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class StoreProduct extends Model
{
    protected $fillable = [
        'store_id',
        'client_uid',
        'name',
        'category',
        'price',
        'stock',
        'unit',
        'description',
        'image_url',
        'attributes_json',
        'is_active',
        'views_count',
    ];

    protected function casts(): array
    {
        return [
            'price' => 'float',
            'stock' => 'integer',
            'attributes_json' => 'array',
            'is_active' => 'boolean',
            'views_count' => 'integer',
        ];
    }

    public function store(): BelongsTo
    {
        return $this->belongsTo(Store::class);
    }
}
