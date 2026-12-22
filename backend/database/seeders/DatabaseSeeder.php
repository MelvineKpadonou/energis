<?php

namespace Database\Seeders;

use App\Models\Disponibilite;
use App\Models\Produit;
use App\Models\Station;
use App\Models\User;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        User::updateOrCreate(
            ['email' => 'admin@energis.test'],
            [
                'nom' => 'Administrateur',
                'prenom' => 'Energis',
                'password' => 'admin1234',
                'role' => 'admin',
                'valide' => true,
            ]
        );

        $gerant = User::updateOrCreate(
            ['email' => 'gerant@energis.test'],
            [
                'nom' => 'Gérant',
                'prenom' => 'Test',
                'password' => 'gerant1234',
                'role' => 'gerant',
                'valide' => true,
            ]
        );

        $produits = collect(['Essence', 'Gasoil', 'Pétrole lampant', 'Gaz domestique'])
            ->map(fn ($nom) => Produit::firstOrCreate(['nom' => $nom]));

        $stations = [
            ['Station Akpakpa', 'Akpakpa, Cotonou', 6.3570, 2.4350, '06h - 22h'],
            ['Station Cadjehoun', 'Cadjehoun, Cotonou', 6.3560, 2.3830, '24h/24'],
            ['Station Fidjrossè', 'Fidjrossè, Cotonou', 6.3600, 2.3500, '07h - 21h'],
        ];

        $statuts = ['disponible', 'stock_faible', 'rupture'];

        foreach ($stations as $i => [$nom, $adresse, $lat, $lng, $horaires]) {
            $station = Station::firstOrCreate(
                ['nom' => $nom],
                [
                    'user_id' => $gerant->id,
                    'adresse' => $adresse,
                    'latitude' => $lat,
                    'longitude' => $lng,
                    'horaires' => $horaires,
                ]
            );

            foreach ($produits as $j => $produit) {
                Disponibilite::firstOrCreate(
                    ['station_id' => $station->id, 'produit_id' => $produit->id],
                    [
                        'statut' => $statuts[($i + $j) % 3],
                        'prix' => 600 + $j * 50,
                    ]
                );
            }
        }
    }
}
