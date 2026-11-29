<?php

namespace Tests\Feature;

use App\Models\AdminAuditLog;
use App\Models\AppRelease;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AdminPhase1EnhancementsTest extends TestCase
{
    use RefreshDatabase;

    private function createSuperAdmin(): User
    {
        return User::create([
            'name' => 'Super Admin',
            'email' => 'superadmin@example.com',
            'password' => 'Password123!',
            'role' => User::ROLE_SUPER_ADMIN,
            'is_active' => true,
        ]);
    }

    public function test_admin_can_search_filter_and_paginate_users(): void
    {
        $admin = $this->createSuperAdmin();

        for ($i = 1; $i <= 22; $i++) {
            User::create([
                'name' => "Customer $i",
                'email' => "customer{$i}@example.com",
                'password' => 'Password123!',
                'role' => User::ROLE_USER,
                'is_active' => $i !== 1,
            ]);
        }

        $target = User::create([
            'name' => 'Budi Santoso',
            'email' => 'budi.kopi@example.com',
            'password' => 'Password123!',
            'role' => User::ROLE_USER,
            'is_active' => true,
        ]);

        // Page 1 shows 20 users out of 24 total
        $resPage1 = $this->actingAs($admin)->get('/admin?tab=audit');
        $resPage1->assertStatus(200);
        $resPage1->assertSee('Manajemen Pengguna, Toko &amp; Produk (24)', false);
        $resPage1->assertSee('Halaman 1 dari 2');

        // Page 2 works
        $resPage2 = $this->actingAs($admin)->get('/admin?tab=audit&users_page=2');
        $resPage2->assertStatus(200);
        $resPage2->assertSee('Halaman 2 dari 2');

        // Search by email
        $resSearch = $this->actingAs($admin)->get('/admin?tab=audit&user_q=budi.kopi&user_status=active&user_role=user');
        $resSearch->assertStatus(200);
        $resSearch->assertSee('Budi Santoso');
        $resSearch->assertSee('Manajemen Pengguna, Toko &amp; Produk (1)', false);

        // Filter suspended only
        $resSusp = $this->actingAs($admin)->get('/admin?tab=audit&user_status=suspended');
        $resSusp->assertStatus(200);
        $resSusp->assertSee('customer1@example.com');
        $resSusp->assertDontSee('budi.kopi@example.com');

        // Risky action confirmations rendered
        $resPage1->assertSee('data-confirm=', false);
        $resPage1->assertSee('#' . $target->id . ' Budi Santoso');
    }

    public function test_admin_can_edit_toggle_and_delete_release_with_rbac(): void
    {
        $admin = $this->createSuperAdmin();
        $analyticsAdmin = User::create([
            'name' => 'Analytics Admin',
            'email' => 'analytics@example.com',
            'password' => 'Password123!',
            'role' => User::ROLE_ANALYTICS_ADMIN,
            'is_active' => true,
        ]);

        $release = AppRelease::create([
            'version' => '1.15.0',
            'build_number' => 40,
            'platform' => 'android',
            'abi' => 'arm64-v8a',
            'download_url' => 'https://example.com/app-v1.15.0.apk',
            'is_active' => true,
            'published_at' => now(),
        ]);

        // Analytics admin cannot mutate releases
        $this->actingAs($analyticsAdmin)
            ->post("/admin/releases/{$release->id}/toggle")
            ->assertStatus(403);

        // Edit release
        $this->actingAs($admin)
            ->put("/admin/releases/{$release->id}", [
                'version' => '1.15.1',
                'build_number' => 41,
                'platform' => 'android',
                'abi' => 'arm64-v8a',
                'download_url' => 'https://example.com/app-v1.15.1.apk',
                'min_supported_version' => '1.14.0',
                'enforce_min_version' => '1',
                'release_notes' => '<p>Perbaikan bug</p><script>alert(1)</script>',
            ])
            ->assertRedirect();

        $release->refresh();
        $this->assertSame('1.15.1', $release->version);
        $this->assertSame(41, $release->build_number);
        $this->assertSame('1.14.0', $release->min_supported_version);
        $this->assertTrue($release->enforce_min_version);
        $this->assertStringNotContainsString('<script>', (string) $release->release_notes);

        // Toggle inactive
        $this->actingAs($admin)
            ->post("/admin/releases/{$release->id}/toggle")
            ->assertRedirect();
        $this->assertFalse($release->fresh()->is_active);

        // Delete release
        $this->actingAs($admin)
            ->delete("/admin/releases/{$release->id}")
            ->assertRedirect();
        $this->assertDatabaseMissing('app_releases', ['id' => $release->id]);

        $this->assertDatabaseHas('admin_audit_logs', ['action' => 'release_updated', 'target_id' => (string) $release->id]);
        $this->assertDatabaseHas('admin_audit_logs', ['action' => 'release_toggled', 'target_id' => (string) $release->id]);
        $this->assertDatabaseHas('admin_audit_logs', ['action' => 'release_deleted', 'target_id' => (string) $release->id]);
    }

    public function test_admin_can_search_filter_and_paginate_audit_logs(): void
    {
        $admin = $this->createSuperAdmin();

        for ($i = 1; $i <= 27; $i++) {
            AdminAuditLog::create([
                'admin_user_id' => $admin->id,
                'action' => $i === 27 ? 'release_deleted' : 'ad_created',
                'target_type' => $i === 27 ? 'app_release' : 'ad_campaign',
                'target_id' => (string) $i,
                'details' => ['seq' => $i],
            ]);
        }

        $resAll = $this->actingAs($admin)->get('/admin?tab=audit');
        $resAll->assertStatus(200);
        $resAll->assertSee('Log Audit Admin (27)');
        $resAll->assertSee('Halaman 1 dari 2');

        $resFiltered = $this->actingAs($admin)->get('/admin?tab=audit&log_action=release_deleted&log_q=app_release');
        $resFiltered->assertStatus(200);
        $resFiltered->assertSee('Log Audit Admin (1)');
        $resFiltered->assertSee('app_release#27');
    }
}
