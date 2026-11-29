<?php

namespace Tests\Feature;

use App\Models\Store;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Tests\TestCase;

class StorefrontAndroidDownloadTest extends TestCase
{
    use RefreshDatabase;

    public function test_storefront_shows_android_download_banner_only_for_android_user_agent(): void
    {
        Cache::put('landing_github_latest_release', [
            'version' => 'v1.15.0',
            'html_url' => 'https://github.com/zusfan-ops/Musik-Player/releases/tag/v1.15.0',
            'groups' => [
                'android_mobile' => [
                    [
                        'name' => 'M3UMusik-v1.15.0-arm64-v8a.apk',
                        'url' => 'https://github.com/zusfan-ops/Musik-Player/releases/download/v1.15.0/M3UMusik-v1.15.0-arm64-v8a.apk',
                        'size' => '38.0 MB',
                    ],
                ],
            ],
        ], now()->addMinutes(10));

        $owner = User::create([
            'name' => 'Owner Cafe',
            'email' => 'owner.cafe@example.com',
            'password' => 'Password123!',
            'role' => User::ROLE_USER,
            'is_active' => true,
        ]);

        $store = Store::create([
            'user_id' => $owner->id,
            'name' => 'Kopi Senja',
            'slug' => 'kopi-senja',
            'store_type' => 'coffeeshop',
            'is_active' => true,
            'is_open' => true,
        ]);

        // Android User-Agent sees download banner with latest GitHub APK
        $androidRes = $this->withHeader(
            'User-Agent',
            'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 Chrome/120.0 Mobile Safari/537.36'
        )->get('/' . $store->slug);

        $androidRes->assertStatus(200);
        $androidRes->assertSee('android-app-banner', false);
        $androidRes->assertSee('Download APK v1.15.0 (38.0 MB)');
        $androidRes->assertSee('https://github.com/zusfan-ops/Musik-Player/releases/download/v1.15.0/M3UMusik-v1.15.0-arm64-v8a.apk', false);

        // Desktop User-Agent does not see Android download banner
        $desktopRes = $this->withHeader(
            'User-Agent',
            'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120.0 Safari/537.36'
        )->get('/' . $store->slug);

        $desktopRes->assertStatus(200);
        $desktopRes->assertDontSee('android-app-banner', false);
    }
}
