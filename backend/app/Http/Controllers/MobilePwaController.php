<?php

namespace App\Http\Controllers;

use Illuminate\View\View;

class MobilePwaController extends Controller
{
    public function index(): View
    {
        return view('mobile_pwa');
    }
}
