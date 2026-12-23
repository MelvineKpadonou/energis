<?php

namespace App\Http\Controllers;

use App\Models\CommandeGaz;
use App\Models\Disponibilite;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class CommandeGazController extends Controller
{
    // GET /api/commandes : mes commandes
    public function index(Request $request)
    {
        $commandes = $request->user()->commandesGaz()
            ->with(['station:id,nom', 'paiements'])
            ->latest()
            ->get();

        return response()->json($commandes);
    }

    // POST /api/commandes
    public function store(Request $request)
    {
        $data = $request->validate([
            'station_id' => 'required|exists:stations,id',
            'type_bouteille' => 'required|in:6kg,12kg',
            'quantite' => 'required|integer|between:1,10',
        ]);

        $gaz = Disponibilite::where('station_id', $data['station_id'])
            ->whereHas('produit', fn ($p) => $p->where('nom', 'Gaz domestique'))
            ->first();

        if (! $gaz || $gaz->statut === 'rupture' || $gaz->prix === null) {
            throw ValidationException::withMessages([
                'station_id' => 'Le gaz n\'est pas disponible dans cette station.',
            ]);
        }

        $commande = $request->user()->commandesGaz()->create([
            'station_id' => $data['station_id'],
            'type_bouteille' => $data['type_bouteille'],
            'quantite' => $data['quantite'],
            'montant_total' => $gaz->prix * $data['quantite'],
        ]);

        return response()->json($commande->load(['station:id,nom', 'paiements']), 201);
    }

    // POST /api/commandes/{commande}/annuler
    public function annuler(Request $request, CommandeGaz $commande)
    {
        abort_if($commande->user_id !== $request->user()->id, 403, 'Cette commande ne t\'appartient pas.');

        if ($commande->statut !== 'en_attente') {
            throw ValidationException::withMessages([
                'statut' => 'Seule une commande en attente peut être annulée.',
            ]);
        }

        if ($commande->paiements()->where('statut', 'reussi')->exists()) {
            throw ValidationException::withMessages([
                'statut' => 'Cette commande est déjà payée, contacte la station pour l\'annuler.',
            ]);
        }

        $commande->update(['statut' => 'annulee']);

        return response()->json($commande->load(['station:id,nom', 'paiements']));
    }
}
