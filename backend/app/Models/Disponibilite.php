<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['station_id', 'produit_id', 'statut', 'prix'])]
class Disponibilite extends Model
{
    public function station()
    {
        return $this->belongsTo(Station::class);
    }

    public function produit()
    {
        return $this->belongsTo(Produit::class);
    }

    public function confirmations()
    {
        return $this->hasMany(Confirmation::class);
    }
}
