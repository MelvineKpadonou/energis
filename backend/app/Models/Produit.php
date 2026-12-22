<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['nom'])]
class Produit extends Model
{
    public function disponibilites()
    {
        return $this->hasMany(Disponibilite::class);
    }
}
