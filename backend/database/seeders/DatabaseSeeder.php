<?php

namespace Database\Seeders;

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
    }
}
