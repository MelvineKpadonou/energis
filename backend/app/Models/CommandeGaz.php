<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['user_id', 'station_id', 'type_bouteille', 'quantite', 'montant_total', 'statut'])]
class CommandeGaz extends Model
{
    protected $table = 'commandes_gaz';

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function station()
    {
        return $this->belongsTo(Station::class);
    }

    public function paiements()
    {
        return $this->hasMany(Paiement::class, 'commande_gaz_id');
    }
}
