<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class AdCampaign extends Model
{
    public const PLACEMENTS = [
        'home_feed' => 'Beranda Utama (Home Feed)',
        'store_feed' => 'Feed Toko & Rekomendasi',
        'storefront' => 'Halaman Profil Toko & Storefront',
        'jellyfin_cinema' => 'Hallsem Cinema (Film Jellyfin)',
        'youtube_feed' => 'NewTube (YouTube)',
        'music_feed' => 'Direktori Musik',
        'tv_feed' => 'Playlist TV & IPTV',
        'classic_movies' => 'Film Klasik',
    ];

    public const PLACEMENT_IMAGE_SPECS = [
        'home_feed' => '1200 × 675 px (Rasio 16:9, max 25MB)',
        'store_feed' => '1080 × 600 px (Rasio 9:5 / 16:9, max 25MB)',
        'storefront' => '1200 × 628 px (Rasio 1.91:1, max 25MB)',
        'jellyfin_cinema' => '1200 × 675 px (Rasio 16:9, max 25MB)',
        'youtube_feed' => '1280 × 720 px (Rasio 16:9, max 25MB)',
        'music_feed' => '1200 × 675 px (Rasio 16:9, max 25MB)',
        'tv_feed' => '1200 × 675 px (Rasio 16:9, max 25MB)',
        'classic_movies' => '1200 × 675 px (Rasio 16:9, max 25MB)',
    ];

    protected $fillable = [
        'title',
        'description',
        'media_type',
        'media_url',
        'target_url',
        'placement',
        'is_active',
        'approval_status',
        'impressions_count',
        'clicks_count',
        'created_by',
        'store_id',
    ];

    protected function casts(): array
    {
        return [
            'is_active' => 'boolean',
            'impressions_count' => 'integer',
            'clicks_count' => 'integer',
        ];
    }

    public function events(): HasMany
    {
        return $this->hasMany(AdEvent::class, 'ad_campaign_id');
    }
}
