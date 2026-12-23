<?php

namespace App\Models;

// use Illuminate\Contracts\Auth\MustVerifyEmail;
use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

#[Fillable(['nom', 'prenom', 'email', 'password', 'role', 'valide', 'bloque'])]
#[Hidden(['password', 'remember_token'])]
class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasApiTokens, HasFactory, Notifiable;

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
            'valide' => 'boolean',
            'bloque' => 'boolean',
        ];
    }

    public function favoris()
    {
        return $this->belongsToMany(Station::class, 'favoris')->withTimestamps();
    }

    public function signalements()
    {
        return $this->hasMany(Signalement::class);
    }

    public function avis()
    {
        return $this->hasMany(Avis::class);
    }

    public function confirmations()
    {
        return $this->hasMany(Confirmation::class);
    }

    public function commandesGaz()
    {
        return $this->hasMany(CommandeGaz::class);
    }

    public function getNomCompletAttribute(): string
{
    return trim($this->nom . ' ' . $this->prenom);
}
}
