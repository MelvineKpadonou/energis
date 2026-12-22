<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['disponibilite_id', 'ancien_statut', 'nouveau_statut'])]
class HistoriqueDisponibilite extends Model
{
    public function disponibilite()
    {
        return $this->belongsTo(Disponibilite::class);
    }
}
