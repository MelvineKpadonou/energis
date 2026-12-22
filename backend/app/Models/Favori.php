<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['user_id', 'station_id'])]
class Favori extends Model
{
    protected $table = 'favoris';

    public function station()
    {
        return $this->belongsTo(Station::class);
    }
}
