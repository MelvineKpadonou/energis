<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Quantité en stock d'un produit dans une station
        Schema::create('stocks', function (Blueprint $table) {
            $table->id();
            $table->foreignId('disponibilite_id')->unique()->constrained()->cascadeOnDelete();
            $table->decimal('quantite', 12, 2)->default(0);
            $table->decimal('seuil_alerte', 12, 2)->default(0);
            $table->timestamps();
        });

        // Une ligne à chaque changement de statut
        Schema::create('historique_disponibilites', function (Blueprint $table) {
            $table->id();
            $table->foreignId('disponibilite_id')->constrained()->cascadeOnDelete();
            $table->string('ancien_statut');
            $table->string('nouveau_statut');
            $table->timestamps();
        });

        // Les livraisons reçues
        Schema::create('approvisionnements', function (Blueprint $table) {
            $table->id();
            $table->foreignId('disponibilite_id')->constrained()->cascadeOnDelete();
            $table->decimal('quantite', 12, 2);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('approvisionnements');
        Schema::dropIfExists('historique_disponibilites');
        Schema::dropIfExists('stocks');
    }
};
