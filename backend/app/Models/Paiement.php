<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['commande_gaz_id', 'user_id', 'montant', 'methode', 'reference', 'statut'])]
class Paiement extends Model
{
    public function commande()
    {
        return $this->belongsTo(CommandeGaz::class, 'commande_gaz_id');
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
