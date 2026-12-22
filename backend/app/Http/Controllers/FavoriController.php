<?php

namespace App\Http\Controllers;

use App\Models\Station;
use Illuminate\Http\Request;

class FavoriController extends Controller
{
    // GET /api/favoris
    public function index(Request $request)
    {
        $stations = $request->user()->favoris()
            ->with('disponibilites.produit')
            ->withAvg('avis', 'note')
            ->withCount('avis')
            ->orderBy('nom')
            ->get()
            ->each(fn ($s) => $s->est_favori = true);

        return response()->json($stations);
    }

    // POST /api/favoris/{station}
    public function store(Request $request, Station $station)
    {
        $request->user()->favoris()->syncWithoutDetaching([$station->id]);

        return response()->json(['message' => 'Ajouté aux favoris'], 201);
    }

    // DELETE /api/favoris/{station}
    public function destroy(Request $request, Station $station)
    {
        $request->user()->favoris()->detach($station->id);

        return response()->json(['message' => 'Retiré des favoris']);
    }
}
