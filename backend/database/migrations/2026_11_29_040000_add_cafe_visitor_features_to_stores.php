<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('stores', function (Blueprint $table) {
            $table->boolean('enable_order_tracking')->default(true)->after('show_on_home');
            $table->boolean('enable_waiter_call')->default(true)->after('enable_order_tracking');
            $table->boolean('enable_wifi_info')->default(false)->after('enable_waiter_call');
            $table->string('wifi_ssid', 100)->nullable()->after('enable_wifi_info');
            $table->string('wifi_password', 100)->nullable()->after('wifi_ssid');
            $table->boolean('enable_table_status')->default(true)->after('wifi_password');
            $table->unsignedInteger('available_tables_count')->default(0)->after('enable_table_status');
            $table->boolean('has_power_outlets')->default(true)->after('available_tables_count');
            $table->boolean('has_smoking_area')->default(false)->after('has_power_outlets');
            $table->string('table_status_note', 160)->nullable()->after('has_smoking_area');
            $table->boolean('enable_menu_modifiers')->default(true)->after('table_status_note');
            $table->json('menu_modifiers_json')->nullable()->after('enable_menu_modifiers');
            $table->boolean('enable_jukebox_queue')->default(true)->after('menu_modifiers_json');
        });

        Schema::table('store_jukebox_requests', function (Blueprint $table) {
            $table->unsignedInteger('votes_count')->default(1)->after('notes');
        });

        Schema::create('store_waiter_calls', function (Blueprint $table) {
            $table->id();
            $table->foreignId('store_id')->constrained('stores')->cascadeOnDelete();
            $table->string('table_number', 20);
            $table->string('call_type', 30)->default('waiter');
            $table->string('notes', 250)->nullable();
            $table->string('status', 20)->default('pending');
            $table->timestamps();

            $table->index(['store_id', 'status', 'created_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('store_waiter_calls');

        Schema::table('store_jukebox_requests', function (Blueprint $table) {
            $table->dropColumn('votes_count');
        });

        Schema::table('stores', function (Blueprint $table) {
            $table->dropColumn([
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
            ]);
        });
    }
};
