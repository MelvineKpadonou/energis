# Energis

Application de gestion et de localisation des stations de gaz.

Energis met en relation les clients, les gérants de stations et les administrateurs
autour d'une plateforme unique : les clients consultent les stations et les prix,
les gérants mettent à jour leurs stocks et disponibilités, les administrateurs
valident les comptes et supervisent l'activité.

- **Backend** : Laravel 12 (API REST)
- **Frontend** : Flutter (Android, iOS, Web, Desktop)
- **Base de données** : MySQL

Auteurs
  -  ADONON Eunice
  -  KPADONOU Melvine
---

## Sommaire

- [Fonctionnalités](#fonctionnalités)
- [Architecture](#architecture)
- [Prérequis](#prérequis)
- [Installation](#installation)
- [Lancement](#lancement)
- [Structure du projet](#structure-du-projet)
- [Documentation des API](#documentation-des-api)
- [Schéma de la base de données](#schéma-de-la-base-de-données)
- [Comptes de test](#comptes-de-test)
- [Contribution](#contribution)
- [Auteurs](#auteurs)

---

## Fonctionnalités

### Espace client
- Consultation des stations et des produits disponibles
- Gestion des favoris
- Dépôt et consultation d'avis sur les stations
- Signalement d'informations erronées
- Commandes de gaz et paiement
- Gestion du profil et du mot de passe

### Espace gérant
- Consultation de ses stations
- Création d'une nouvelle station (nom, adresse, horaires, coordonnées GPS)
- Modification des horaires
- Mise à jour du statut, du prix et du stock des produits
- Approvisionnement des stocks
- Consultation de l'historique des changements et des livraisons

### Espace administrateur
- Statistiques par zone (stations, avis, signalements, favoris, commandes)
- Historique des validations de gérants
- Historique des suppressions
- Historique et gestion des blocages
- Validation des comptes gérants
- Envoi d'annonces aux utilisateurs

---

## Architecture
energis/
├── backend/ API REST Laravel
└── frontend/ Application Flutter

Le backend expose une API JSON consommée par le frontend.
L'authentification se fait par **Laravel Sanctum** (tokens Bearer).

---

## Prérequis

### Backend
- PHP >= 8.2
- Composer
- MySQL >= 8.0
- Extensions PHP : `pdo_mysql`, `mbstring`, `openssl`, `tokenizer`, `xml`, `ctype`, `json`

### Frontend
- Flutter >= 3.10
- Dart >= 3.0
- Android Studio / Xcode selon la plateforme cible

---

## Installation

### 1. Cloner le dépôt

```bash
git clone <url-du-depot> energis
cd energis
cd backend
composer install
cp .env.example .env
php artisan key:generate

Configurer la base de données dans .env :
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=energis_db
DB_USERNAME=root
DB_PASSWORD=

Créer la base puis lancer les migrations et les seeders :

mysql -u root -p -e "CREATE DATABASE energis_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
php artisan migrate
php artisan db:seed

cd ../frontend
flutter pub get

Configurer l'URL de l'API dans lib/config/api_config.dart :

class ApiConfig {
  static const baseUrl = 'http://10.0.2.2:8000/api'; // émulateur Android
  // static const baseUrl = 'http://localhost:8000/api'; // iOS / Web / Desktop
}


### Bloc 4 — Lancement et structure backend

```markdown
## Lancement

### Backend

```bash
cd backend
php artisan serve

cd frontend
flutter run