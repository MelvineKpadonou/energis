<?php

namespace App\Http\Controllers;

use App\Models\CommandeGaz;
use Illuminate\Http\Request;

class GerantCommandeController extends Controller
{
    // GET /api/gerant/commandes?statut=acceptee
    public function index(Request $request)
    {
        $user = $request->user();

        abort_unless(
            $user->role === 'gerant' && $user->valide,
            403,
            'Réservé aux gérants validés.'
        );

        $query = CommandeGaz::whereHas('station', fn ($s) => $s->where('user_id', $user->id))
            ->with(['user:id,nom,prenom', 'station:id,nom', 'paiements']);

        if ($statut = $request->query('statut')) {
            $query->where('statut', $statut);
        }

        $commandes = $query->latest()->get()->map(fn ($c) => [
            'id' => $c->id,
            'client' => $c->user->prenom.' '.mb_substr($c->user->nom, 0, 1).'.',
            'station' => $c->station->nom,
            'type_bouteille' => $c->type_bouteille,
            'quantite' => $c->quantite,
            'montant_total' => $c->montant_total,
            'statut' => $c->statut,
            'paiements' => $c->paiements
                ->map(fn ($p) => ['methode' => $p->methode, 'statut' => $p->statut])
                ->values(),
            'created_at' => $c->created_at->toIso8601String(),
        ])->values();

        return response()->json($commandes);
    }
}
