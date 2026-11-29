<?php

use App\Http\Controllers\Admin\AdminController;
use App\Http\Controllers\LandingController;
use App\Http\Controllers\MobilePwaController;
use App\Http\Controllers\StorefrontController;
use Illuminate\Support\Facades\Route;

Route::get('/', [LandingController::class, 'index'])->name('landing');
Route::get('/mobile', [MobilePwaController::class, 'index'])->name('mobile.pwa');

Route::prefix('admin')->name('admin.')->group(function () {
    Route::get('/login', [AdminController::class, 'showLogin'])->name('login');
    Route::post('/login', [AdminController::class, 'login'])
        ->middleware('throttle:login')
        ->name('login.submit');

    Route::middleware(['auth', 'admin.role'])->group(function () {
        Route::get('/', [AdminController::class, 'dashboard'])->name('dashboard');
        Route::post('/logout', [AdminController::class, 'logout'])->name('logout');

        Route::middleware('admin.role:super_admin,content_admin')->group(function () {
            Route::post('/announcements', [AdminController::class, 'storeAnnouncement'])->name('announcements.store');
            Route::post('/announcements/{announcement}/toggle', [AdminController::class, 'toggleAnnouncement'])->name('announcements.toggle');
            Route::delete('/announcements/{announcement}', [AdminController::class, 'deleteAnnouncement'])->name('announcements.delete');
            Route::post('/releases', [AdminController::class, 'storeRelease'])->name('releases.store');
            Route::put('/releases/{release}', [AdminController::class, 'updateRelease'])->name('releases.update');
            Route::post('/releases/{release}/toggle', [AdminController::class, 'toggleRelease'])->name('releases.toggle');
            Route::delete('/releases/{release}', [AdminController::class, 'deleteRelease'])->name('releases.delete');
            Route::post('/m3u-sources', [AdminController::class, 'storeM3uSource'])->name('m3u-sources.store');
            Route::post('/m3u-sources/{m3uSource}/toggle', [AdminController::class, 'toggleM3uSource'])->name('m3u-sources.toggle');
            Route::post('/m3u-sources/{m3uSource}/publish', [AdminController::class, 'publishM3uSource'])->name('m3u-sources.publish');
            Route::post('/m3u-sources/{m3uSource}/stream-status', [AdminController::class, 'updateM3uStreamStatus'])->name('m3u-sources.stream-status');
            Route::post('/m3u-sources/{m3uSource}/rollback/{version}', [AdminController::class, 'rollbackM3uSource'])->name('m3u-sources.rollback');
            Route::delete('/m3u-sources/{m3uSource}', [AdminController::class, 'deleteM3uSource'])->name('m3u-sources.delete');
            Route::post('/ads', [AdminController::class, 'storeAd'])->name('ads.store');
            Route::post('/ads/{ad}/toggle', [AdminController::class, 'toggleAd'])->name('ads.toggle');
            Route::post('/ads/{ad}/approve', [AdminController::class, 'approveAd'])->name('ads.approve');
            Route::post('/ads/{ad}/reject', [AdminController::class, 'rejectAd'])->name('ads.reject');
            Route::delete('/ads/{ad}', [AdminController::class, 'deleteAd'])->name('ads.delete');
        });

        Route::middleware('admin.role:super_admin,analytics_admin')->group(function () {
            Route::post('/feedback/{feedback}/status', [AdminController::class, 'updateFeedbackStatus'])->name('feedback.status');
            Route::post('/feedback/{feedback}/reply', [AdminController::class, 'replyFeedback'])->name('feedback.reply');
            Route::post('/analytics/prune', [AdminController::class, 'pruneAnalytics'])->name('analytics.prune');
        });

        Route::middleware('admin.role:super_admin')->group(function () {
            Route::post('/users/{targetUser}/toggle', [AdminController::class, 'toggleUserActive'])->name('users.toggle');
            Route::post('/users/{targetUser}/suspend', [AdminController::class, 'suspendUser'])->name('users.suspend');
            Route::delete('/users/{targetUser}', [AdminController::class, 'deleteUser'])->name('users.delete');
        });
    });
});

// Public Storefront Domain Routes: https://mediacenter.ordr.my.id/{namatoko}
Route::get('/{storeSlug}', [StorefrontController::class, 'show'])
    ->where('storeSlug', '[a-z0-9\-]{3,64}')
    ->name('storefront.show');
Route::post('/{storeSlug}/order', [StorefrontController::class, 'placeOrder'])
    ->where('storeSlug', '[a-z0-9\-]{3,64}')
    ->middleware('throttle:20,1')
    ->name('storefront.order');
Route::post('/{storeSlug}/review', [StorefrontController::class, 'submitReview'])
    ->where('storeSlug', '[a-z0-9\-]{3,64}')
    ->middleware('throttle:10,1')
    ->name('storefront.review');
Route::post('/{storeSlug}/jukebox', [StorefrontController::class, 'requestJukebox'])
    ->where('storeSlug', '[a-z0-9\-]{3,64}')
    ->middleware('throttle:15,1')
    ->name('storefront.jukebox');
