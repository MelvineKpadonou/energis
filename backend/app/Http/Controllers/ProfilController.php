<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

class ProfilController extends Controller
{
    // GET /api/profil
    public function show(Request $request)
    {
        return response()->json($request->user());
    }

    // PUT /api/profil
    public function update(Request $request)
    {
        $user = $request->user();

        $data = $request->validate([
            'nom' => 'required|string|max:255',
            'prenom' => 'required|string|max:255',
            'email' => ['required', 'email', Rule::unique('users', 'email')->ignore($user->id)],
        ]);

        $user->update($data); // le rôle n'est jamais modifiable ici

        return response()->json($user->fresh());
    }

    // PUT /api/profil/mot-de-passe
    public function motDePasse(Request $request)
    {
        $data = $request->validate([
            'mot_de_passe_actuel' => 'required|string',
            'nouveau_mot_de_passe' => 'required|string|min:6|confirmed',
        ]);

        $user = $request->user();

        if (! Hash::check($data['mot_de_passe_actuel'], $user->password)) {
            throw ValidationException::withMessages([
                'mot_de_passe_actuel' => 'Le mot de passe actuel est incorrect.',
            ]);
        }

        $user->update(['password' => $data['nouveau_mot_de_passe']]);

        // Déconnecte les autres appareils, garde celui-ci
        $user->tokens()
            ->where('id', '!=', $request->user()->currentAccessToken()->id)
            ->delete();

        return response()->json(['message' => 'Mot de passe modifié']);
    }
}
