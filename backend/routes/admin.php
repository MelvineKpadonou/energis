<?php

use App\Http\Controllers\AdminController;
use Illuminate\Support\Facades\Route;

// Toutes ces adresses commencent par /api/admin et demandent d'être connecté en tant quadmin
Route::middleware('auth:sanctum')->prefix('admin')->group(function () {
    Route::get('/statistiques-zone', [AdminController::class, 'statistiquesZone']);
    Route::get('/historique-validation', [AdminController::class, 'historiqueValidation']);
    Route::get('/historique-suppression', [AdminController::class, 'historiqueSuppression']);
    Route::get('/historique-blocage', [AdminController::class, 'historiqueBlocage']);
    Route::post('/annonce', [AdminController::class, 'envoyerAnnonce']);
});
