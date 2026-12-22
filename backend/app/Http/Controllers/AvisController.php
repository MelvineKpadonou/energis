<?php

namespace App\Http\Controllers;

use App\Models\Avis;
use App\Models\Station;
use Illuminate\Http\Request;

class AvisController extends Controller
{
    // GET /api/stations/{station}/avis
    public function index(Request $request, Station $station)
    {
        $liste = $station->avis()->with('user:id,nom,prenom')->latest()->get();
        $mon = $liste->firstWhere('user_id', $request->user()->id);

        return response()->json([
            'moyenne' => $liste->count() ? round($liste->avg('note'), 1) : null,
            'total' => $liste->count(),
            'mon_avis' => $mon ? $this->format($mon) : null,
            'avis' => $liste->map(fn ($a) => $this->format($a))->values(),
        ]);
    }

    // POST /api/stations/{station}/avis : crée ou remplace mon avis
    public function store(Request $request, Station $station)
    {
        $data = $request->validate([
            'note' => 'required|integer|between:1,5',
            'commentaire' => 'nullable|string|max:500',
        ]);

        $avis = Avis::updateOrCreate(
            ['user_id' => $request->user()->id, 'station_id' => $station->id],
            $data
        );

        return response()->json(
            $this->format($avis->load('user:id,nom,prenom')),
            $avis->wasRecentlyCreated ? 201 : 200
        );
    }

    // DELETE /api/stations/{station}/avis : supprime mon avis
    public function destroy(Request $request, Station $station)
    {
        Avis::where('user_id', $request->user()->id)
            ->where('station_id', $station->id)
            ->delete();

        return response()->json(['message' => 'Avis supprimé']);
    }

    private function format(Avis $a): array
    {
        return [
            'id' => $a->id,
            'note' => $a->note,
            'commentaire' => $a->commentaire,
            'auteur' => $a->user->prenom.' '.mb_substr($a->user->nom, 0, 1).'.',
            'date' => $a->updated_at->toIso8601String(),
        ];
    }
}
