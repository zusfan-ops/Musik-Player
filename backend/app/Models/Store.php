<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Store extends Model
{
    public const TYPES = [
        'coffeeshop',
        'resto',
        'retail',
        'jasa',
        'rental_kendaraan',
        'homestay',
        'umum',
    ];

    public const RESERVED_SLUGS = [
        'admin',
        'api',
        'up',
        'login',
        'register',
        'logout',
        'storage',
        'sanctum',
        'images',
        'css',
        'js',
        'favicon.ico',
        'robots.txt',
    ];

    public const DEFAULT_MENU_MODIFIERS = [
        'Hot',
        'Ice',
        'Less Sugar',
        'Normal Sugar',
        'Extra Shot',
        'Oat Milk',
    ];

    protected $fillable = [
        'user_id',
        'name',
        'slug',
        'store_type',
        'description',
        'address',
        'latitude',
        'longitude',
        'whatsapp_number',
        'tables_count',
        'qris_image_url',
        'google_maps_review_url',
        'opening_hours',
        'is_open',
        'staff_pin_hash',
        'now_playing_title',
        'now_playing_artist',
        'rating_avg',
        'rating_count',
        'is_active',
        'show_on_home',
        'enable_order_tracking',
        'enable_waiter_call',
        'enable_wifi_info',
        'wifi_ssid',
        'wifi_password',
        'enable_table_status',
        'available_tables_count',
        'has_power_outlets',
        'has_smoking_area',
        'table_status_note',
        'enable_menu_modifiers',
        'menu_modifiers_json',
        'enable_jukebox_queue',
        'views_count',
    ];

    protected $hidden = [
        'staff_pin_hash',
    ];

    protected function casts(): array
    {
        return [
            'latitude' => 'float',
            'longitude' => 'float',
            'tables_count' => 'integer',
            'is_open' => 'boolean',
            'rating_avg' => 'float',
            'rating_count' => 'integer',
            'is_active' => 'boolean',
            'show_on_home' => 'boolean',
            'enable_order_tracking' => 'boolean',
            'enable_waiter_call' => 'boolean',
            'enable_wifi_info' => 'boolean',
            'enable_table_status' => 'boolean',
            'available_tables_count' => 'integer',
            'has_power_outlets' => 'boolean',
            'has_smoking_area' => 'boolean',
            'enable_menu_modifiers' => 'boolean',
            'menu_modifiers_json' => 'array',
            'enable_jukebox_queue' => 'boolean',
            'views_count' => 'integer',
        ];
    }

    public function waiterCalls(): HasMany
    {
        return $this->hasMany(StoreWaiterCall::class);
    }

    public function owner(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function products(): HasMany
    {
        return $this->hasMany(StoreProduct::class);
    }

    public function customers(): HasMany
    {
        return $this->hasMany(StoreCustomer::class);
    }

    public function orders(): HasMany
    {
        return $this->hasMany(StoreOrder::class)->orderByDesc('created_at');
    }

    public function bookings(): HasMany
    {
        return $this->hasMany(StoreBooking::class)->orderByDesc('booking_time');
    }

    public function vouchers(): HasMany
    {
        return $this->hasMany(StoreVoucher::class)->orderByDesc('created_at');
    }

    public function reviews(): HasMany
    {
        return $this->hasMany(StoreReview::class)->orderByDesc('created_at');
    }

    public function jukeboxRequests(): HasMany
    {
        return $this->hasMany(StoreJukeboxRequest::class)->orderByDesc('created_at');
    }

    public function financeEntries(): HasMany
    {
        return $this->hasMany(StoreFinanceEntry::class)->orderByDesc('occurred_at');
    }

    public function adCampaigns(): HasMany
    {
        return $this->hasMany(AdCampaign::class)->orderByDesc('created_at');
    }

    public function scopePubliclyVisible(Builder $query): Builder
    {
        return $query->where('is_active', true)
            ->whereHas('owner', function (Builder $uq) {
                $uq->where('is_active', true)
                    ->where(function (Builder $sq) {
                        $sq->whereNull('suspended_until')
                            ->orWhere('suspended_until', '<=', now());
                    });
            });
    }
}
