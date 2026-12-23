<?php

namespace App\Http\Controllers;

use App\Models\Avis;
use App\Models\CommandeGaz;
use App\Models\Favori;
use App\Models\Signalement;
use App\Models\Station;
use App\Models\User;
use Illuminate\Http\Request;

class AdminController extends Controller
{
    // GET /api/admin/statistiques-zone
    public function statistiquesZone(Request $request)
{
    $stations = Station::with(['disponibilites.produit', 'avis', 'favorisPar'])
        ->when($request->query('zone'), fn ($q, $zone) => $q->where('zone', $zone))
        ->get();

    $stats = [
        'total_stations' => $stations->count(),
        'stations_par_zone' => $stations->groupBy('zone')->map->count()->toArray(),
        'total_avis' => Avis::count(),
        'notes_moyennes' => Station::withAvg('avis', 'note')->get()->pluck('note_avg')->toArray(),
        'total_signalements' => Signalement::count(),
        'signalements_par_type' => Signalement::selectRaw('type, count(*) as total')->groupBy('type')->get()->toArray(),
        'total_favoris' => Favori::count(),
        'total_commandes' => CommandeGaz::count(),
        'commandes_par_statut' => CommandeGaz::selectRaw('statut, count(*) as total')->groupBy('statut')->get()->toArray(),
    ];

    return response()->json($stats);
}

    // GET /api/admin/historique-validation
    public function historiqueValidation(Request $request)
    {
        $users = User::where('role', 'gerant')
            ->withCount('signalements as nb_signalements')
            ->get();

        $validationHistory = [];

        foreach ($users as $user) {
            $validatedAt = $user->updated_at ?? null;
            $validationHistory[] = [
                'user_id' => $user->id,
                'nom_complet' => $user->nomComplet,
                'email' => $user->email,
                'est_valide' => $user->valide,
                'date_validation' => $validatedAt,
                'nb_signalements' => $user->nb_signalements,
            ];
        }

        return response()->json($validationHistory);
    }

    // GET /api/admin/historique-suppression
    public function historiqueSuppression(Request $request)
    {
        $deletions = [];

        // Historique des avis supprimés
        $avisCount = Avis::count();

        // Historique des favoris retirés (via journalisation ou on peut suivre les détachements)
        // On récupère les favoris actuels et leurs timestamps de modification
        $favorisRecent = Favori::latest('updated_at')->take(20)->get();

        foreach ($favorisRecent as $favori) {
            $deletions[] = [
                'type' => 'favori',
                'user_id' => $favori->user_id,
                'station_id' => $favori->station_id,
                'date' => $favori->updated_at,
            ];
        }

        // Historique des signalements (ceux qui ont été traités/traitables)
        $signalementsRecent = Signalement::latest('created_at')->take(20)->get();

        foreach ($signalementsRecent as $signalement) {
            $deletions[] = [
                'type' => 'signalement',
                'user_id' => $signalement->user_id,
                'station_id' => $signalement->station_id,
                'type' => $signalement->type,
                'date' => $signalement->created_at,
            ];
        }

        // Trier par date décroissante
        usort($deletions, fn ($a, $b) => $b['date'] <=> $a['date']);

        return response()->json([
            'total_destructions' => $avisCount + count($favorisRecent) + count($signalementsRecent),
            'evenements' => array_slice($deletions, 0, 50),
        ]);
    }

    // GET /api/admin/historique-blocage
    public function historiqueBlocage(Request $request)
    {
        $users = User::where('role', 'gerant')
            ->whereNotNull('valide')
            ->get();

        $blockageHistory = [];

        foreach ($users as $user) {
            $blockageHistory[] = [
                'user_id' => $user->id,
                'nom_complet' => $user->nomComplet,
                'email' => $user->email,
                'est_bloque' => ! $user->valide,
                'date_inscription' => $user->created_at,
                'date_validation' => $user->updated_at,
            ];
        }

        // Trier par date de validation décroissante
        usort($blockageHistory, fn ($a, $b) => ($b['date_validation'] ?? 0) <=> ($a['date_validation'] ?? 0));

        return response()->json($blockageHistory);
    }

    // POST /api/admin/gerants/{id}/valider
    public function validerGerant(Request $request, int $id)
    {
        $user = User::where('role', 'gerant')->findOrFail($id);

        $user->valide = true;
        $user->save();

        return response()->json([
            'status' => 'validé',
            'user_id' => $user->id,
            'valide' => $user->valide,
        ]);
    }

    // POST /api/admin/annonce
    public function envoyerAnnonce(Request $request)
    {
        $data = $request->validate([
            'titre' => 'required|string|max:200',
            'message' => 'required|string',
            'zone' => 'nullable|string',
            'cible' => 'required|in:tous,gerants,clients',
        ]);

        // Pour l'instant, on retourne une confirmation
        // Dans une implémentation complète, ceci enverrait des notifications push/email
        $data['id_admin'] = $request->user()->id;
        $data['created_at'] = now();

        return response()->json([
            'status' => 'envoyé',
            'annonce' => $data,
        ]);
    }

    public function statistiques()
{
    return response()->json([
        'total_utilisateurs' => User::count(),
        'total_gerants' => User::where('role', 'gerant')->count(),
        'total_clients' => User::where('role', 'client')->count(),
        'gerants_en_attente' => User::where('role', 'gerant')->where('valide', false)->count(),
        'gerants_bloques' => User::where('role', 'gerant')->where('bloque', true)->count(),
        'total_stations' => Station::count(),
    ]);
}

public function gerantsAValider()
{
    return response()->json(
        User::where('role', 'gerant')->where('valide', false)->where('bloque', false)
            ->orderBy('created_at', 'desc')->get()
    );
}

public function gerantsABloquer()
{
    return response()->json(
        User::where('role', 'gerant')->where('bloque', true)
            ->orderBy('created_at', 'desc')->get()
    );
}

public function bloquerGerant(Request $request, int $id)
{
    $user = User::where('role', 'gerant')->findOrFail($id);
    $user->bloque = true;
    $user->save();
    return response()->json(['status' => 'bloqué', 'user_id' => $user->id]);
}

public function debloquerGerant(Request $request, int $id)
{
    $user = User::where('role', 'gerant')->findOrFail($id);
    $user->bloque = false;
    $user->save();
    return response()->json(['status' => 'débloqué', 'user_id' => $user->id]);
}
}
