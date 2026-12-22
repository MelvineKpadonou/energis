<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;

class SignalementController extends Controller
{
    // GET /api/signalements : mes signalements
    public function index(Request $request)
    {
        $signalements = $request->user()->signalements()
            ->with(['station:id,nom', 'produit:id,nom'])
            ->latest()
            ->get();

        return response()->json($signalements);
    }

    // POST /api/signalements
    public function store(Request $request)
    {
        $data = $request->validate([
            'station_id' => 'required|exists:stations,id',
            'produit_id' => 'nullable|exists:produits,id',
            'type' => 'required|in:information_fausse,file_attente,station_fermee,autre',
            'description' => 'nullable|string|max:500',
        ]);

        $signalement = $request->user()->signalements()->create($data);

        return response()->json($signalement, 201);
    }
}
