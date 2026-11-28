<?php

namespace Tests\Feature;

use App\Models\Store;
use App\Models\StoreOrder;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class CafeVisitorFeaturesTest extends TestCase
{
    use RefreshDatabase;

    public function test_owner_can_toggle_cafe_visitor_features_and_visitors_can_use_enabled_ones(): void
    {
        $owner = User::factory()->create(['is_active' => true]);
        $ownerToken = $owner->createToken('pos')->plainTextToken;

        $this->withHeader('Authorization', 'Bearer ' . $ownerToken)
            ->putJson('/api/v1/store/me', [
                'name' => 'Kopi Senja',
                'slug' => 'kopi-senja',
                'store_type' => 'coffeeshop',
                'is_open' => true,
                'enable_order_tracking' => true,
                'enable_waiter_call' => true,
                'enable_wifi_info' => true,
                'wifi_ssid' => 'KopiSenja-Guest',
                'wifi_password' => 'ngopidulu123',
                'enable_table_status' => true,
                'available_tables_count' => 5,
                'has_power_outlets' => true,
                'has_smoking_area' => true,
                'table_status_note' => 'Indoor AC + Colokan',
                'enable_menu_modifiers' => true,
                'menu_modifiers_json' => ['Hot', 'Ice', 'Less Sugar'],
                'enable_jukebox_queue' => true,
            ])
            ->assertOk();

        $store = Store::where('slug', 'kopi-senja')->firstOrFail();

        StoreOrder::create([
            'store_id' => $store->id,
            'order_code' => 'ORD-TRACK1',
            'customer_name' => 'Budi',
            'customer_whatsapp' => '0812345678',
            'table_number' => 'B2',
            'items_json' => [],
            'total_amount' => 25000,
            'status' => 'preparing',
        ]);

        // Visitor tracks order
        $this->getJson('/api/v1/stores/kopi-senja/orders/track?order_code=ORD-TRACK1')
            ->assertOk()
            ->assertJsonPath('data.status', 'preparing')
            ->assertJsonPath('data.table_number', 'B2');

        // Visitor calls waiter
        $callRes = $this->postJson('/api/v1/stores/kopi-senja/waiter-calls', [
            'table_number' => 'B2',
            'call_type' => 'bill',
            'notes' => 'Minta QRIS',
        ])->assertStatus(201);
        $callId = $callRes->json('data.id');

        // Owner marks waiter call handled
        $this->withHeader('Authorization', 'Bearer ' . $ownerToken)
            ->patchJson('/api/v1/store/waiter-calls/' . $callId, ['status' => 'handled'])
            ->assertOk()
            ->assertJsonPath('data.status', 'handled');

        // Visitor requests and votes jukebox song
        $jbRes = $this->postJson('/api/v1/stores/kopi-senja/jukebox', [
            'song_title' => 'Separuh Aku',
            'artist_name' => 'Noah',
            'table_number' => 'B2',
        ])->assertStatus(201);
        $jbId = $jbRes->json('data.id');

        $this->postJson('/api/v1/stores/kopi-senja/jukebox/' . $jbId . '/vote')
            ->assertOk()
            ->assertJsonPath('data.votes_count', 2);

        // Public store payload exposes configs + jukebox queue
        $this->getJson('/api/v1/stores/kopi-senja')
            ->assertOk()
            ->assertJsonPath('data.wifi_ssid', 'KopiSenja-Guest')
            ->assertJsonPath('data.available_tables_count', 5)
            ->assertJsonPath('data.jukebox_queue.0.votes_count', 2);

        // Owner disables waiter call & order tracking -> returns 403
        $this->withHeader('Authorization', 'Bearer ' . $ownerToken)
            ->putJson('/api/v1/store/me', [
                'name' => 'Kopi Senja',
                'slug' => 'kopi-senja',
                'store_type' => 'coffeeshop',
                'enable_order_tracking' => false,
                'enable_waiter_call' => false,
                'enable_jukebox_queue' => false,
            ])
            ->assertOk();

        $this->getJson('/api/v1/stores/kopi-senja/orders/track?order_code=ORD-TRACK1')
            ->assertStatus(403);
        $this->postJson('/api/v1/stores/kopi-senja/waiter-calls', [
            'table_number' => 'B2',
            'call_type' => 'waiter',
        ])->assertStatus(403);
    }

    public function test_rental_kendaraan_and_homestay_store_types_persist_product_attributes(): void
    {
        $owner1 = User::factory()->create(['is_active' => true]);
        $t1 = $owner1->createToken('pos')->plainTextToken;

        $this->withHeader('Authorization', 'Bearer ' . $t1)
            ->putJson('/api/v1/store/me', [
                'name' => 'Garasi Nusantara',
                'slug' => 'garasi-nusantara',
                'store_type' => 'rental_kendaraan',
                'is_open' => true,
                'products' => [
                    [
                        'client_uid' => 'unit-avanza',
                        'name' => 'Toyota Avanza',
                        'category' => 'MPV',
                        'price' => 350000,
                        'stock' => 3,
                        'unit' => 'hari',
                        'attributes' => [
                            'vehicle_type' => 'Mobil',
                            'rental_period' => 'Harian',
                            'transmission' => 'Matic',
                            'seats' => 7,
                            'with_driver' => false,
                        ],
                    ],
                ],
            ])
            ->assertOk();

        $this->getJson('/api/v1/stores/garasi-nusantara')
            ->assertOk()
            ->assertJsonPath('data.store_type', 'rental_kendaraan')
            ->assertJsonPath('data.products.0.unit', 'hari')
            ->assertJsonPath('data.products.0.attributes.vehicle_type', 'Mobil')
            ->assertJsonPath('data.products.0.attributes.transmission', 'Matic');

        $owner2 = User::factory()->create(['is_active' => true]);
        $t2 = $owner2->createToken('pos')->plainTextToken;

        $this->withHeader('Authorization', 'Bearer ' . $t2)
            ->putJson('/api/v1/store/me', [
                'name' => 'Kost Harmoni',
                'slug' => 'kost-harmoni',
                'store_type' => 'homestay',
                'is_open' => true,
                'products' => [
                    [
                        'client_uid' => 'kamar-vip',
                        'name' => 'Kamar VIP AC',
                        'category' => 'VIP',
                        'price' => 1500000,
                        'stock' => 2,
                        'unit' => 'bulan',
                        'attributes' => [
                            'property_type' => 'Kost',
                            'rental_period' => 'Bulanan',
                            'bedrooms' => 1,
                            'bathrooms' => 1,
                            'furnished' => true,
                        ],
                    ],
                ],
            ])
            ->assertOk();

        $this->getJson('/api/v1/stores/kost-harmoni')
            ->assertOk()
            ->assertJsonPath('data.store_type', 'homestay')
            ->assertJsonPath('data.products.0.unit', 'bulan')
            ->assertJsonPath('data.products.0.attributes.property_type', 'Kost')
            ->assertJsonPath('data.products.0.attributes.furnished', true);
    }
}
