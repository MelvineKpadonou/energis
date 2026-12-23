<?php

use App\Http\Controllers\GerantController;
use Illuminate\Support\Facades\Route;

// Toutes ces adresses commencent par /api/gerant et demandent d'être connecté
Route::middleware('auth:sanctum')->prefix('gerant')->group(function () {
    Route::get('/stations', [GerantController::class, 'stations']);
    Route::post('/stations', [GerantController::class, 'creerStation']);
    Route::patch('/stations/{station}', [GerantController::class, 'modifierHoraires']);
    Route::get('/stations/{station}/historique', [GerantController::class, 'historique']);
    Route::patch('/disponibilites/{disponibilite}', [GerantController::class, 'modifierDisponibilite']);
    Route::put('/disponibilites/{disponibilite}/stock', [GerantController::class, 'modifierStock']);
    Route::post('/disponibilites/{disponibilite}/approvisionnements', [GerantController::class, 'approvisionner']);
});
