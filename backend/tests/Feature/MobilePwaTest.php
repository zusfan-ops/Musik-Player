<?php

namespace Tests\Feature;

use App\Models\AdCampaign;
use App\Models\Announcement;
use App\Models\M3uSource;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class MobilePwaTest extends TestCase
{
    use RefreshDatabase;

    public function test_mobile_pwa_route_renders_successfully(): void
    {
        $response = $this->get('/mobile');

        $response->assertOk()
            ->assertSee('MediaCenter Mobile (PWA)')
            ->assertSee('/mobile-manifest.webmanifest')
            ->assertSee('/mobile-sw.js')
            ->assertSee('Hallsem Cinema')
            ->assertSee('Film Klasik')
            ->assertSee('YouTube');
    }

    public function test_landing_page_does_not_show_mobile_pwa_button(): void
    {
        $response = $this->get('/');

        $response->assertOk()
            ->assertDontSee('Buka Versi Mobile (PWA)')
            ->assertDontSee('Versi Mobile (PWA)');
    }

    public function test_pwa_jellyfin_movies_and_id_validation(): void
    {
        Http::fake([
            'https://film.hallosemarang.com/*' => Http::response([
                'Items' => [
                    [
                        'Id' => 'abcdef1234567890abcdef1234567890',
                        'Name' => 'Sample Movie',
                        'ProductionYear' => 2024,
                        'RunTimeTicks' => 36000000000,
                        'Genres' => ['Action'],
                        'Overview' => 'Test movie.',
                    ],
                ],
            ], 200),
        ]);

        $this->getJson('/api/v1/pwa/jellyfin/movies')
            ->assertOk()
            ->assertJsonPath('data.0.title', 'Sample Movie');

        $this->getJson('/api/v1/pwa/jellyfin/image/invalid-id!')
            ->assertStatus(400);
    }

    public function test_pwa_m3u_playlists_and_channels_parse(): void
    {
        $src = M3uSource::create([
            'name' => 'TV Indonesia Test',
            'category' => 'TV',
            'source_type' => 'url',
            'source_url' => 'https://example.com/tv.m3u',
            'content_sha256' => hash('sha256', 'test'),
            'status' => 'published',
            'is_active' => true,
        ]);

        Http::fake([
            'https://api.github.com/*' => Http::response([], 200),
            'https://example.com/tv.m3u' => Http::response(
                "#EXTM3U\n#EXTINF:-1 group-title=\"News\",Channel Satu\nhttps://stream.example.com/live.m3u8\n",
                200
            ),
        ]);

        $this->getJson('/api/v1/pwa/m3u-playlists')
            ->assertOk()
            ->assertJsonFragment(['id' => 'db:' . $src->id]);

        $this->getJson('/api/v1/pwa/m3u-channels?id=db:' . $src->id)
            ->assertOk()
            ->assertJsonPath('data.0.title', 'Channel Satu')
            ->assertJsonPath('data.0.group', 'News');
    }

    public function test_admin_wysiwyg_sanitizes_script_and_preserves_rich_html(): void
    {
        $admin = User::factory()->create([
            'role' => User::ROLE_SUPER_ADMIN,
            'is_active' => true,
        ]);

        $this->actingAs($admin)
            ->get('/admin')
            ->assertOk()
            ->assertSee('announcement-editor')
            ->assertSee('release-notes-editor')
            ->assertSee('ad-placement-select')
            ->assertSee('1200 × 675 px')
            ->assertSee('1080 × 600 px')
            ->assertSee('quill');

        $this->actingAs($admin)
            ->post(route('admin.announcements.store'), [
                'title' => 'Pengumuman Kaya',
                'type' => 'feature',
                'body' => '<p><strong>Halo</strong> <em>User</em>!</p><script>alert(1)</script><ul><li>Baru</li></ul>',
            ])
            ->assertRedirect();

        $ann = Announcement::first();
        $this->assertNotNull($ann);
        $this->assertStringContainsString('<strong>Halo</strong>', $ann->body);
        $this->assertStringContainsString('<ul><li>Baru</li></ul>', $ann->body);
        $this->assertStringNotContainsString('<script>', $ann->body);
    }

    public function test_ads_all_placement_returns_both_home_and_store_feed_ads(): void
    {
        AdCampaign::create([
            'title' => 'Yuk buka toko',
            'media_type' => 'image',
            'media_url' => 'https://mediacenter.ordr.my.id/uploads/ads/sample.png',
            'placement' => 'store_feed',
            'is_active' => true,
            'approval_status' => 'approved',
        ]);

        AdCampaign::create([
            'title' => 'Promo Cinema',
            'media_type' => 'image',
            'media_url' => 'https://mediacenter.ordr.my.id/uploads/ads/cinema.png',
            'placement' => 'jellyfin_cinema',
            'is_active' => true,
            'approval_status' => 'approved',
        ]);

        $this->getJson('/api/v1/ads?placement=store_feed')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.title', 'Yuk buka toko');

        $this->getJson('/api/v1/ads?placement=jellyfin_cinema')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.title', 'Promo Cinema');

        $this->getJson('/api/v1/ads?placement=all')
            ->assertOk()
            ->assertJsonCount(2, 'data');
    }
}
