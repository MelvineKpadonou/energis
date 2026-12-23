<?php

namespace App\Http\Controllers;

use App\Models\CommandeGaz;
use Illuminate\Http\Request;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class PaiementController extends Controller
{
    // POST /api/commandes/{commande}/paiement
    public function store(Request $request, CommandeGaz $commande)
    {
        abort_if($commande->user_id !== $request->user()->id, 403, 'Cette commande ne t\'appartient pas.');

        $data = $request->validate([
            'methode' => 'required|in:mtn_momo,moov_money,celtiis_cash,especes',
            'telephone' => 'required_unless:methode,especes|nullable|digits_between:8,10',
        ]);

        if ($commande->statut === 'annulee') {
            throw ValidationException::withMessages([
                'methode' => 'Cette commande est annulée.',
            ]);
        }

        if ($commande->paiements()->whereIn('statut', ['reussi', 'en_attente'])->exists()) {
            throw ValidationException::withMessages([
                'methode' => 'Un paiement existe déjà pour cette commande.',
            ]);
        }

        $especes = $data['methode'] === 'especes';

        // Simulation : un numéro finissant par 00 est refusé
        $refuse = ! $especes && str_ends_with((string) $data['telephone'], '00');

        $paiement = $commande->paiements()->create([
            'user_id' => $request->user()->id,
            'montant' => $commande->montant_total, // calculé par le serveur
            'methode' => $data['methode'],
            'reference' => $especes ? null : 'SIM-'.Str::upper(Str::random(10)),
            'statut' => $especes ? 'en_attente' : ($refuse ? 'echoue' : 'reussi'),
        ]);

        if ($refuse) {
            throw ValidationException::withMessages([
                'telephone' => 'Paiement refusé par l\'opérateur. Vérifie ton solde et réessaie.',
            ]);
        }

        if ($commande->statut === 'en_attente') {
            $commande->update(['statut' => 'acceptee']);
        }

        return response()->json($paiement, 201);
    }
}
