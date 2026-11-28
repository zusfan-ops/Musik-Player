<?php

use App\Http\Controllers\Api\V1\AnalyticsController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\FeedbackController;
use App\Http\Controllers\Api\V1\PublicController;
use App\Http\Controllers\Api\V1\PwaMediaController;
use App\Http\Controllers\Api\V1\StoreApiController;
use App\Http\Controllers\Api\V1\SyncController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    // Public, unauthenticated endpoints (guest-first)
    Route::get('/health', [PublicController::class, 'health']);
    Route::get('/app-config', [PublicController::class, 'appConfig']);
    Route::get('/announcements', [PublicController::class, 'announcements']);
    Route::get('/releases/latest', [PublicController::class, 'latestRelease']);
    Route::get('/m3u-sources', [PublicController::class, 'm3uSources']);
    Route::get('/m3u-sources/{m3uSource}/download', [PublicController::class, 'downloadM3uSource'])
        ->name('api.v1.m3u-sources.download');

    Route::prefix('pwa')->middleware('throttle:api')->group(function () {
        Route::get('/jellyfin/movies', [PwaMediaController::class, 'jellyfinMovies']);
        Route::get('/jellyfin/image/{itemId}', [PwaMediaController::class, 'jellyfinImage']);
        Route::get('/jellyfin/stream/{itemId}', [PwaMediaController::class, 'jellyfinStream']);
        Route::get('/m3u-playlists', [PwaMediaController::class, 'm3uPlaylists']);
        Route::get('/m3u-channels', [PwaMediaController::class, 'm3uChannels']);
        Route::get('/youtube/search', [PwaMediaController::class, 'youtubeSearch']);
    });

    Route::get('/stores/discover', [StoreApiController::class, 'discover']);
    Route::get('/stores/{slug}', [StoreApiController::class, 'show']);
    Route::post('/stores/{slug}/track', [StoreApiController::class, 'trackView']);
    Route::get('/stores/{slug}/orders/track', [StoreApiController::class, 'trackOrder'])
        ->middleware('throttle:api');
    Route::post('/stores/{slug}/waiter-calls', [StoreApiController::class, 'createWaiterCall'])
        ->middleware('throttle:20,1');
    Route::post('/stores/{slug}/jukebox', [StoreApiController::class, 'requestPublicJukebox'])
        ->middleware('throttle:15,1');
    Route::post('/stores/{slug}/jukebox/{jukeboxRequest}/vote', [StoreApiController::class, 'voteJukebox'])
        ->middleware('throttle:30,1');
    Route::get('/ads', [StoreApiController::class, 'ads']);
    Route::post('/ads/{ad}/click', [StoreApiController::class, 'trackAdClick']);

    Route::post('/analytics/events', [AnalyticsController::class, 'storeEvents'])
        ->middleware('throttle:analytics');
    Route::delete('/analytics/installation/{installationId}', [AnalyticsController::class, 'deleteInstallationEvents'])
        ->middleware('throttle:analytics');

    Route::get('/feedback', [FeedbackController::class, 'index'])
        ->middleware('throttle:api');
    Route::post('/feedback', [FeedbackController::class, 'store'])
        ->middleware('throttle:feedback');
    Route::get('/feedback/{feedback}', [FeedbackController::class, 'show'])
        ->middleware('throttle:api');
    Route::post('/feedback/{feedback}/reply', [FeedbackController::class, 'reply'])
        ->middleware('throttle:feedback');

    // Optional authentication
    Route::prefix('auth')->group(function () {
        Route::post('/register', [AuthController::class, 'register'])->middleware('throttle:login');
        Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:login');
        Route::post('/forgot-password', [AuthController::class, 'forgotPassword'])->middleware('throttle:password_reset');
        Route::post('/reset-password', [AuthController::class, 'resetPassword'])->middleware('throttle:password_reset');

        Route::middleware(['auth:sanctum', 'throttle:api'])->group(function () {
            Route::post('/logout', [AuthController::class, 'logout']);
            Route::post('/refresh', [AuthController::class, 'refresh']);
        });
    });

    // Authenticated account & opt-in sync
    Route::middleware(['auth:sanctum', 'throttle:api'])->group(function () {
        Route::get('/me', [AuthController::class, 'me']);
        Route::patch('/me', [AuthController::class, 'updateMe']);
        Route::get('/me/devices', [AuthController::class, 'devices']);
        Route::delete('/me/devices/{device}', [AuthController::class, 'revokeDevice']);
        Route::get('/me/export', [AuthController::class, 'exportData']);
        Route::delete('/me', [AuthController::class, 'deleteAccount']);

        Route::get('/sync', [SyncController::class, 'index']);
        Route::put('/sync', [SyncController::class, 'upsert']);
        Route::delete('/sync', [SyncController::class, 'destroySyncData']);

        Route::get('/playlists', [SyncController::class, 'playlistsIndex']);
        Route::post('/playlists', [SyncController::class, 'playlistsStore']);
        Route::get('/playlists/{playlist}', [SyncController::class, 'playlistsShow']);
        Route::put('/playlists/{playlist}', [SyncController::class, 'playlistsUpdate']);
        Route::delete('/playlists/{playlist}', [SyncController::class, 'playlistsDestroy']);

        Route::get('/watch-progress', [SyncController::class, 'watchProgressIndex']);
        Route::put('/watch-progress', [SyncController::class, 'watchProgressUpsert']);

        Route::get('/store/me', [StoreApiController::class, 'myStore']);
        Route::put('/store/me', [StoreApiController::class, 'upsertMyStore']);
        Route::post('/store/products/sync', [StoreApiController::class, 'syncProductsOnly']);
        Route::post('/store/me/qris', [StoreApiController::class, 'uploadQris']);
        Route::post('/store/me/verify-pin', [StoreApiController::class, 'verifyStaffPin']);
        Route::get('/store/orders', [StoreApiController::class, 'ordersIndex']);
        Route::patch('/store/orders/{order}', [StoreApiController::class, 'updateOrderStatus']);
        Route::post('/stores/{slug}/bookings', [StoreApiController::class, 'bookTable']);
        Route::patch('/store/bookings/{booking}', [StoreApiController::class, 'updateBookingStatus']);
        Route::post('/store/vouchers', [StoreApiController::class, 'storeVoucher']);
        Route::delete('/store/vouchers/{voucher}', [StoreApiController::class, 'deleteVoucher']);
        Route::post('/store/jukebox/now-playing', [StoreApiController::class, 'updateNowPlaying']);
        Route::patch('/store/jukebox/{jukeboxRequest}', [StoreApiController::class, 'updateJukeboxStatus']);
        Route::patch('/store/waiter-calls/{waiterCall}', [StoreApiController::class, 'updateWaiterCallStatus']);
        Route::post('/store/finance/sync', [StoreApiController::class, 'syncFinance']);
        Route::post('/store/boost-ad', [StoreApiController::class, 'submitBoostAd']);
        Route::get('/stores/{slug}/chat', [StoreApiController::class, 'getBuyerChat']);
        Route::post('/stores/{slug}/chat', [StoreApiController::class, 'sendBuyerChat']);
        Route::post('/stores/{slug}/orders', [StoreApiController::class, 'placeBuyerOrder']);
        Route::get('/store/chats', [StoreApiController::class, 'ownerChatsIndex']);
        Route::post('/store/chats/{customerUserId}/reply', [StoreApiController::class, 'ownerReplyChat']);
    });
});
