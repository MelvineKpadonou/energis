<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['disponibilite_id', 'quantite', 'seuil_alerte'])]
class Stock extends Model
{
    public function disponibilite()
    {
        return $this->belongsTo(Disponibilite::class);
    }
}
