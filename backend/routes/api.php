<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\AvisController;
use App\Http\Controllers\CommandeGazController;
use App\Http\Controllers\FavoriController;
use App\Http\Controllers\PaiementController;
use App\Http\Controllers\ProfilController;
use App\Http\Controllers\SignalementController;
use App\Http\Controllers\StationController;
use App\Models\Produit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me', fn (Request $request) => $request->user());

    // Interface client
    Route::get('/stations', [StationController::class, 'index']);
    Route::get('/stations/{station}', [StationController::class, 'show']);
    Route::get('/produits', fn () => Produit::orderBy('nom')->get());
    Route::get('/favoris', [FavoriController::class, 'index']);
    Route::post('/favoris/{station}', [FavoriController::class, 'store']);
    Route::delete('/favoris/{station}', [FavoriController::class, 'destroy']);
    Route::get('/signalements', [SignalementController::class, 'index']);
    Route::post('/signalements', [SignalementController::class, 'store'])->middleware('throttle:10,1');
    Route::get('/stations/{station}/avis', [AvisController::class, 'index']);
    Route::post('/stations/{station}/avis', [AvisController::class, 'store']);
    Route::delete('/stations/{station}/avis', [AvisController::class, 'destroy']);
    Route::get('/commandes', [CommandeGazController::class, 'index']);
    Route::post('/commandes', [CommandeGazController::class, 'store']);
    Route::post('/commandes/{commande}/annuler', [CommandeGazController::class, 'annuler']);
    Route::post('/commandes/{commande}/paiement', [PaiementController::class, 'store'])->middleware('throttle:10,1');
    Route::get('/profil', [ProfilController::class, 'show']);
    Route::put('/profil', [ProfilController::class, 'update']);
    Route::put('/profil/mot-de-passe', [ProfilController::class, 'motDePasse']);
});

// Interface administrateur
require __DIR__.'/admin.php';

// Interface gérant
require __DIR__.'/gerant.php';
