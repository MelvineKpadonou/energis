<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['user_id', 'nom', 'adresse', 'latitude', 'longitude', 'horaires'])]
class Station extends Model
{
    public function gerant()
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function disponibilites()
    {
        return $this->hasMany(Disponibilite::class);
    }

    public function avis()
    {
        return $this->hasMany(Avis::class);
    }

    public function favorisPar()
    {
        return $this->belongsToMany(User::class, 'favoris')->withTimestamps();
    }
}
