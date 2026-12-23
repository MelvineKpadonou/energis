<?php

use App\Http\Controllers\AdminController;
use Illuminate\Support\Facades\Route;

// Toutes ces adresses commencent par /api/admin et demandent d'être connecté en tant quadmin
Route::middleware('auth:sanctum')->prefix('admin')->group(function () {
    Route::get('/statistiques', [AdminController::class, 'statistiques']);
    Route::get('/statistiques-zone', [AdminController::class, 'statistiquesZone']);
    Route::get('/historique-validation', [AdminController::class, 'historiqueValidation']);
    Route::get('/historique-suppression', [AdminController::class, 'historiqueSuppression']);
    Route::get('/historique-blocage', [AdminController::class, 'historiqueBlocage']);
    Route::get('/gerants/a-valider', [AdminController::class, 'gerantsAValider']);
    Route::get('/gerants/a-bloquer', [AdminController::class, 'gerantsABloquer']);
    Route::post('/gerants/{id}/valider', [AdminController::class, 'validerGerant']);
    Route::post('/gerants/{id}/bloquer', [AdminController::class, 'bloquerGerant']);
    Route::post('/gerants/{id}/debloquer', [AdminController::class, 'debloquerGerant']);
    Route::post('/annonce', [AdminController::class, 'envoyerAnnonce']);
});
