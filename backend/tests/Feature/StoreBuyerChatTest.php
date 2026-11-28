<?php

namespace Tests\Feature;

use App\Models\Store;
use App\Models\StoreProduct;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class StoreBuyerChatTest extends TestCase
{
    use RefreshDatabase;

    public function test_registered_buyer_and_store_owner_can_chat_two_way(): void
    {
        $owner = User::create([
            'name' => 'Owner Toko',
            'email' => 'chat-owner@example.com',
            'password' => Hash::make('Password123!'),
            'role' => User::ROLE_USER,
            'is_active' => true,
        ]);

        $buyer = User::create([
            'name' => 'Pembeli Akun',
            'email' => 'chat-buyer@example.com',
            'phone' => '081299988877',
            'password' => Hash::make('Password123!'),
            'role' => User::ROLE_USER,
            'is_active' => true,
        ]);

        $store = Store::create([
            'user_id' => $owner->id,
            'name' => 'Kayangan',
            'slug' => 'kayangan',
            'store_type' => 'umum',
            'is_active' => true,
            'is_open' => true,
            'show_on_home' => true,
        ]);

        // Guest cannot access buyer chat
        $this->postJson('/api/v1/stores/kayangan/chat', ['body' => 'Halo'])
            ->assertStatus(401);

        // Registered buyer sends message
        $buyerToken = $buyer->createToken('buyer')->plainTextToken;
        $this->withHeader('Authorization', 'Bearer ' . $buyerToken)
            ->postJson('/api/v1/stores/kayangan/chat', [
                'body' => 'Halo kak, Espresso masih ready?',
            ])
            ->assertStatus(201)
            ->assertJsonPath('data.sender_type', 'buyer');

        // Store owner sees thread and replies
        $this->app['auth']->forgetGuards();
        $ownerToken = $owner->createToken('owner')->plainTextToken;
        $this->withHeader('Authorization', 'Bearer ' . $ownerToken)
            ->getJson('/api/v1/store/chats')
            ->assertStatus(200)
            ->assertJsonPath('data.0.customer_user_id', $buyer->id)
            ->assertJsonPath('data.0.unread_count', 1);

        $this->withHeader('Authorization', 'Bearer ' . $ownerToken)
            ->postJson('/api/v1/store/chats/' . $buyer->id . '/reply', [
                'body' => 'Ready kak, silakan dipesan!',
            ])
            ->assertStatus(201)
            ->assertJsonPath('data.sender_type', 'owner');

        // Buyer sees both messages
        $this->app['auth']->forgetGuards();
        $this->withHeader('Authorization', 'Bearer ' . $buyerToken)
            ->getJson('/api/v1/stores/kayangan/chat')
            ->assertStatus(200)
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.1.sender_type', 'owner');
    }

    public function test_registered_buyer_can_checkout_cart_to_store_pos_queue(): void
    {
        $owner = User::factory()->create(['is_active' => true]);
        $buyer = User::factory()->create([
            'name' => 'Pembeli Kopi',
            'phone' => '081234567890',
            'is_active' => true,
        ]);

        $store = Store::create([
            'user_id' => $owner->id,
            'name' => 'Kayangan',
            'slug' => 'kayangan-pos',
            'store_type' => 'coffeeshop',
            'is_active' => true,
            'is_open' => true,
            'show_on_home' => true,
        ]);

        $product = StoreProduct::create([
            'store_id' => $store->id,
            'client_uid' => 'prod-espresso-1',
            'name' => 'Espresso',
            'category' => 'Coffee',
            'price' => 18000,
            'stock' => 25,
            'unit' => 'cup',
            'is_active' => true,
        ]);

        $this->postJson('/api/v1/stores/kayangan-pos/orders', [
            'items' => [['product_id' => $product->id, 'qty' => 2]],
        ])->assertStatus(401);

        $buyerToken = $buyer->createToken('buyer-device')->plainTextToken;
        $this->withHeader('Authorization', 'Bearer ' . $buyerToken)
            ->postJson('/api/v1/stores/kayangan-pos/orders', [
                'items' => [['product_id' => $product->id, 'qty' => 2]],
                'table_number' => 'A3',
                'notes' => 'Less sugar',
            ])
            ->assertStatus(201)
            ->assertJsonPath('data.status', 'queued')
            ->assertJsonPath('data.total_amount', 36000);

        $ownerToken = $owner->createToken('owner-device')->plainTextToken;
        $this->app['auth']->forgetGuards();
        $this->withHeader('Authorization', 'Bearer ' . $ownerToken)
            ->getJson('/api/v1/store/orders')
            ->assertStatus(200)
            ->assertJsonPath('data.0.customer_name', 'Pembeli Kopi')
            ->assertJsonPath('data.0.table_number', 'A3');
    }
}
