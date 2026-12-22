# Ma partie : l'interface Gérant

## 1. Installation

1. Fais une copie du dossier `C:\Users\USER\energis` (sauvegarde).
2. Extrais le zip dans le projet :

```
tar -xf %USERPROFILE%\Downloads\gerant.zip -C C:\Users\USER\energis
```

3. WampServer démarré, crée les nouvelles tables :

```
cd C:\Users\USER\energis\backend
php artisan migrate
php artisan db:seed
php artisan serve
```

Si `migrate` affiche une erreur sur la table `users` ou « clé trop longue », et seulement si la base ne contient que des données d'essai :

```
php artisan migrate:fresh --seed
```

(cette commande **efface** toutes les tables de la base, puis les recrée).

4. Dans un deuxième terminal, émulateur démarré :

```
cd C:\Users\USER\energis\frontend
flutter pub get
flutter run -d emulator-5554
```

## 2. Compte pour tester

- Email : `gerant@energis.test`
- Mot de passe : `gerant1234`

Ce compte est déjà validé et possède 3 stations. Un compte gérant que tu inscris toi-même reste « en attente » tant que l'administrateur ne l'a pas validé.

## 3. Scénario de démonstration

1. Se connecter en gérant.
2. Cliquer sur **Rupture** pour l'essence.
3. **Stock** : quantité 500, alerte 1000. Le statut passe à « Stock faible » et une alerte orange apparaît.
4. **Livraison** : 5000. Le statut repasse à « Disponible ».
5. Modifier un **prix** et les **horaires**.
6. Ouvrir l'**historique** (icône en haut).

## 4. Comment ça marche

Quand on clique sur un bouton, voici le trajet :

`écran Flutter` → `gerant_service.dart` → `route Laravel` → `GerantController` → `base MySQL` → réponse → l'écran se recharge.

### Côté Laravel (le back)

| Fichier | Rôle |
|---|---|
| `routes/gerant.php` | La liste des adresses du gérant |
| `GerantController.php` | Ce que fait le serveur pour chaque adresse |
| `Models/Stock.php`, etc. | Un modèle représente une table |
| `migrations/..._create_gerant_tables.php` | Construit les 3 nouvelles tables |

Notions à connaître :

- **Route** : relie une adresse à une fonction. `Route::get('/stations', ...)` répond à la demande « donne-moi les stations ».
- **GET** lit, **POST** ajoute, **PUT** et **PATCH** modifient.
- **auth:sanctum** : il faut être connecté. L'application envoie un **jeton** (token) reçu à la connexion.
- **validate** : refuse les données incorrectes (prix négatif, statut inconnu).
- **verifierProprietaire** : un gérant ne peut modifier que ses stations. Sinon le serveur répond 403 (interdit).
- **transaction** : la livraison et le nouveau stock sont enregistrés ensemble, ou pas du tout.

La règle du statut automatique (fonction `statutSelonStock`) :

- stock = 0 → rupture
- stock ≤ seuil → stock faible
- sinon → disponible

### Les 3 nouvelles tables

| Table | Contenu |
|---|---|
| `stocks` | quantité et seuil d'alerte d'un produit dans une station |
| `historique_disponibilites` | ancien statut, nouveau statut, date |
| `approvisionnements` | quantité livrée, date |

### Côté Flutter (le front)

| Fichier | Rôle |
|---|---|
| `models/gerant.dart` | Transforme le JSON reçu en objets Dart |
| `services/gerant_service.dart` | Envoie les demandes au serveur |
| `pages/gerant/gerant_home.dart` | Écran principal |
| `pages/gerant/produit_card.dart` | La carte d'un produit avec ses boutons |
| `pages/gerant/saisie_dialog.dart` | La petite fenêtre de saisie |
| `pages/gerant/historique_page.dart` | Les deux onglets d'historique |

Notions à connaître :

- **JSON** : le format texte échangé entre l'application et le serveur.
- **async / await** : « attends la réponse du serveur avant de continuer ».
- **StatefulWidget** : un écran qui peut changer. **setState** le redessine.

## 5. Questions possibles du prof

**Comment sait-on que l'utilisateur est un gérant ?** Son `role` vaut `gerant`. `auth_gate.dart` affiche alors `GerantHome`, et le serveur revérifie à chaque demande.

**Pourquoi vérifier aussi côté serveur ?** Parce que quelqu'un peut appeler l'API sans passer par l'application.

**Comment le client voit-il le changement ?** Client et gérant lisent la même table `disponibilites`. Le client voit le nouveau statut en rafraîchissant son écran.

## 6. À dire au groupe

Fichiers existants modifiés (tous les autres sont nouveaux) :

- `backend/routes/api.php` : une ligne ajoutée à la fin (`require`)
- `backend/app/Providers/AppServiceProvider.php` : longueur des textes pour MySQL
- `frontend/lib/auth_gate.dart` : deux lignes d'import
