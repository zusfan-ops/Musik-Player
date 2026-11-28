<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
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
            ->assertSee('Film Klasik');
    }

    public function test_landing_page_has_mobile_pwa_button(): void
    {
        $response = $this->get('/');

        $response->assertOk()
            ->assertSee('/mobile')
            ->assertSee('Buka Versi Mobile (PWA)');
    }
}
