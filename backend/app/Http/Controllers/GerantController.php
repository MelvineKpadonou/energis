<?php

namespace App\Http\Controllers;

use App\Models\Approvisionnement;
use App\Models\Disponibilite;
use App\Models\HistoriqueDisponibilite;
use App\Models\Station;
use App\Models\Stock;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class GerantController extends Controller
{
    // GET /api/gerant/stations : les stations du gérant connecté
    public function stations(Request $request)
    {
        $this->verifierGerant($request);

        $stations = Station::with('disponibilites.produit')
            ->where('user_id', $request->user()->id)
            ->orderBy('nom')
            ->get();

        // On ajoute le stock à chaque disponibilité
        foreach ($stations as $station) {
            foreach ($station->disponibilites as $disponibilite) {
                $this->ajouterStock($disponibilite);
            }
        }

        return response()->json($stations);
    }

    // PATCH /api/gerant/stations/{station}
    public function modifierHoraires(Request $request, Station $station)
    {
        $this->verifierProprietaire($request, $station);

        $data = $request->validate([
            'horaires' => 'required|string|max:100',
        ]);

        $station->update($data);

        return response()->json($station);
    }

    // PATCH /api/gerant/disponibilites/{disponibilite} : statut et/ou prix
    public function modifierDisponibilite(Request $request, Disponibilite $disponibilite)
    {
        $this->verifierProprietaire($request, $disponibilite->station);

        $data = $request->validate([
            'statut' => 'sometimes|required|in:disponible,stock_faible,rupture',
            'prix' => 'sometimes|required|numeric|min:0|max:999999',
        ]);

        if (isset($data['prix'])) {
            $disponibilite->prix = $data['prix'];
            $disponibilite->save();
        }

        if (isset($data['statut'])) {
            $this->changerStatut($disponibilite, $data['statut']);
        }

        return $this->reponse($disponibilite);
    }

    // PUT /api/gerant/disponibilites/{disponibilite}/stock
    public function modifierStock(Request $request, Disponibilite $disponibilite)
    {
        $this->verifierProprietaire($request, $disponibilite->station);

        $data = $request->validate([
            'quantite' => 'required|numeric|min:0|max:9999999',
            'seuil_alerte' => 'required|numeric|min:0|max:9999999',
        ]);

        DB::transaction(function () use ($disponibilite, $data) {
            $stock = Stock::updateOrCreate(
                ['disponibilite_id' => $disponibilite->id],
                $data
            );
            $this->changerStatut($disponibilite, $this->statutSelonStock($stock));
        });

        return $this->reponse($disponibilite);
    }

    // POST /api/gerant/disponibilites/{disponibilite}/approvisionnements
    public function approvisionner(Request $request, Disponibilite $disponibilite)
    {
        $this->verifierProprietaire($request, $disponibilite->station);

        $data = $request->validate([
            'quantite' => 'required|numeric|min:0.01|max:9999999',
        ]);

        // transaction : tout est enregistré, ou rien du tout
        DB::transaction(function () use ($disponibilite, $data) {
            Approvisionnement::create([
                'disponibilite_id' => $disponibilite->id,
                'quantite' => $data['quantite'],
            ]);

            $stock = Stock::firstOrCreate(
                ['disponibilite_id' => $disponibilite->id],
                ['quantite' => 0, 'seuil_alerte' => 0]
            );
            $stock->quantite = $stock->quantite + $data['quantite'];
            $stock->save();

            $this->changerStatut($disponibilite, $this->statutSelonStock($stock));
        });

        return $this->reponse($disponibilite);
    }

    // GET /api/gerant/stations/{station}/historique
    public function historique(Request $request, Station $station)
    {
        $this->verifierProprietaire($request, $station);

        $ids = $station->disponibilites()->pluck('id');

        $changements = HistoriqueDisponibilite::with('disponibilite.produit')
            ->whereIn('disponibilite_id', $ids)
            ->latest('id')
            ->limit(100)
            ->get();

        $livraisons = Approvisionnement::with('disponibilite.produit')
            ->whereIn('disponibilite_id', $ids)
            ->latest('id')
            ->limit(100)
            ->get();

        return response()->json([
            'changements' => $changements,
            'approvisionnements' => $livraisons,
        ]);
    }

    // ----- Fonctions internes -----

    private function verifierGerant(Request $request): void
    {
        $user = $request->user();

        abort_unless(
            $user->role === 'gerant' && $user->valide,
            403,
            'Réservé aux gérants validés.'
        );
    }

    // Un gérant ne peut modifier que SES stations
    private function verifierProprietaire(Request $request, Station $station): void
    {
        $this->verifierGerant($request);

        abort_unless(
            (int) $station->user_id === (int) $request->user()->id,
            403,
            'Cette station ne vous appartient pas.'
        );
    }

    private function changerStatut(Disponibilite $disponibilite, string $nouveau): void
    {
        if ($disponibilite->statut !== $nouveau) {
            HistoriqueDisponibilite::create([
                'disponibilite_id' => $disponibilite->id,
                'ancien_statut' => $disponibilite->statut,
                'nouveau_statut' => $nouveau,
            ]);
            $disponibilite->statut = $nouveau;
            $disponibilite->save();
        } else {
            // même statut confirmé : on met à jour l'heure de dernière mise à jour
            $disponibilite->touch();
        }
    }

    private function statutSelonStock(Stock $stock): string
    {
        if ($stock->quantite <= 0) {
            return 'rupture';
        }

        return $stock->quantite <= $stock->seuil_alerte ? 'stock_faible' : 'disponible';
    }

    private function ajouterStock(Disponibilite $disponibilite): void
    {
        $disponibilite->setAttribute(
            'stock',
            Stock::where('disponibilite_id', $disponibilite->id)->first()
        );
    }

    private function reponse(Disponibilite $disponibilite)
    {
        $disponibilite->refresh()->load('produit');
        $this->ajouterStock($disponibilite);

        return response()->json($disponibilite);
    }

    public function creerStation(Request $request)
{
    $data = $request->validate([
        'nom' => 'required|string|max:150',
        'adresse' => 'required|string|max:255',
        'latitude' => 'nullable|numeric',
        'longitude' => 'nullable|numeric',
        'horaires' => 'nullable|string|max:100',
    ]);

    $data['user_id'] = $request->user()->id;

    $station = Station::create($data);

    return response()->json($station, 201);
}
}
