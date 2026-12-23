<?php

namespace App\Http\Controllers;

use App\Models\Station;
use Illuminate\Http\Request;

class StationController extends Controller
{
    // GET /api/stations?q=akpakpa&produit=1&statut=disponible
    public function index(Request $request)
    {
        $userId = $request->user()->id;

        $query = Station::with('disponibilites.produit')
            ->withAvg('avis', 'note')
            ->withCount('avis')
            ->withExists([
                'favorisPar as est_favori' => fn ($f) => $f->where('users.id', $userId),
            ]);

        if ($q = $request->query('q')) {
            $query->where(function ($s) use ($q) {
                $s->where('nom', 'like', "%{$q}%")
                    ->orWhere('adresse', 'like', "%{$q}%");
            });
        }

        if ($produit = $request->query('produit')) {
            $statut = $request->query('statut');

            $query->whereHas('disponibilites', function ($d) use ($produit, $statut) {
                $d->where('produit_id', $produit);
                if ($statut) {
                    $d->where('statut', $statut);
                }
            });
        }

        return response()->json($query->orderBy('nom')->get());
    }

    // GET /api/stations/{id}
    public function show(Request $request, Station $station)
    {
        $userId = $request->user()->id;

        $station->load('disponibilites.produit')
            ->loadAvg('avis', 'note')
            ->loadCount('avis')
            ->loadExists([
                'favorisPar as est_favori' => fn ($f) => $f->where('users.id', $userId),
            ]);

        return response()->json($station);
    }
}
