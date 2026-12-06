# LUMA — TP2 Développement Mobile (MIAGE - EMSI)

LUMA, c'est la petite boutique de vêtements en ligne que j'ai construite pour ce TP. On se
connecte, on parcourt les vêtements, on regarde le détail d'un article, on le met dans son
panier et on peut modifier son profil. Depuis le profil, on peut aussi ajouter un nouveau
vêtement : il suffit de choisir une photo, et sa catégorie est trouvée automatiquement par
un modèle d'IA que j'ai entraîné.

J'ai choisi le nom LUMA parce que je voulais quelque chose de court, simple et qui sonne
comme une vraie marque de mode. L'application est faite avec Flutter, elle tourne dans
Google Chrome (version web) et les données sont stockées dans Firebase Cloud Firestore.

---

## 🔐 Comptes de test

Pour tester l'application, connectez-vous avec l'un de ces deux comptes :

| # | Login | Password |
|:-:|---|---|
| 1 | yasmine.benali | Ysm!2024#Flt |
| 2 | karim.elidrissi | K@rim_Miaged9 |

> Ces comptes sont enregistrés dans la collection Firestore `Users`.
> Un login inconnu, un mauvais mot de passe ou des champs vides affichent un message d'erreur, et l'application reste fonctionnelle.

---

## Lancer le projet

Il faut Flutter et Google Chrome, car l'application s'exécute dans le
navigateur.

```bash
flutter pub get
flutter run -d chrome
```

Quelques commandes que j'ai utilisées pendant le développement :

```bash

Pas besoin de configurer Firebase : le projet est déjà relié au projet Firebase
`projet-flutter-5cdbc` (plateforme web) via `lib/firebase_options.dart`.

---

## Fonctionnalités

Les six User Stories de l'énoncé sont faites, il n'y a pas de fonctionnalité non réalisée.

| User Story | Statut | Ce qui est fait |
|------------|--------|-----------------|
| US#1 [MVP] Interface de login | Réalisée | Une barre avec le nom de l'application, les champs Login et Password (masqué) et le bouton « Se connecter ». La connexion est vérifiée en base. Si l'utilisateur n'existe pas, si le mot de passe est faux ou si les champs sont vides, un message s'affiche dans la console et à l'écran, et l'application continue de fonctionner. |
| US#2 [MVP] Liste des vêtements | Réalisée | Une barre de navigation en bas (Acheter, Panier, Profil) avec des icônes ; l'onglet actif est d'une autre couleur. Tous les vêtements de la base s'affichent dans une liste qui défile (en grille), avec l'image, le titre, la taille et le prix. Un clic ouvre le détail. |
| US#3 [MVP] Détail d'un vêtement | Réalisée | Image, titre, catégorie, taille, marque et prix, avec les boutons « Retour » et « Ajouter au panier » (le vêtement est ajouté en base dans le panier de l'utilisateur). |
| US#4 [MVP] Le panier | Réalisée | Les vêtements du panier (image, titre, taille, prix), le total général, et une croix à droite de chaque article pour le retirer. La liste et le total se mettent à jour tout seuls. Il n'y a aucun autre bouton sur cette page. |
| US#5 [MVP] Profil utilisateur | Réalisée | Les informations sont lues en base : login (non modifiable), password (masqué), anniversaire, adresse, code postal (clavier numérique, chiffres uniquement) et ville. « Valider » enregistre en base et « Se déconnecter » ramène à la page de login. |
| US#6 Ajouter un vêtement (IA) | Réalisée | Un bouton « Ajouter un vêtement » sur le profil ouvre un formulaire : image, titre, catégorie (non modifiable, trouvée par l'IA à partir de l'image), taille, marque et prix en dirhams (MAD), avec le clavier numérique et les centimes acceptés (ex. 199.90). « Valider » enregistre le vêtement en base. |

---

## Partie IA (US#6)

Quand on ajoute un vêtement, on ne choisit pas sa catégorie : elle est déduite de la photo.

Pour ça, j'ai entraîné un modèle de classification d'images sur
[Teachable Machine](https://teachablemachine.withgoogle.com/) (Google), qui fonctionne par
transfert d'apprentissage à partir de MobileNet. Mon modèle est en ligne ici :
https://teachablemachine.withgoogle.com/models/sp9maUQXo/

Il reconnaît 4 classes : Haut, Manteau, Pantalon et Short. Dans la base, elles sont
enregistrées sous la forme Hauts, Manteaux, Pantalons et Shorts. Le professeur a indiqué en
cours que 3 catégories suffisaient ; j'en ai pris 4.

Je l'ai entraîné avec 29 photos libres de droits issues d'[Unsplash](https://unsplash.com/),
que j'ai triées par classe dans [`ia_images/<Classe>/`](ia_images) :

| Classe | Nombre d'images |
|--------|-----------------|
| Haut | 8 |
| Pantalon | 7 |
| Short | 6 |
| Manteau | 8 |

**Résultat** : d'après mes tests, le modèle est fiable à environ 80 %.

**Comment ça marche dans l'application** : l'utilisateur choisit une image dans ses fichiers. `web/index.html` charge TensorFlow.js et la bibliothèque Teachable Machine,
et le modèle n'est téléchargé qu'une seule fois. Ensuite, `ClassifierService.predictCategory`
envoie l'image au modèle (`model.predict`), qui renvoie la classe la plus probable avec sa
probabilité, et le champ Catégorie est rempli automatiquement.

**Seuil de confiance** : je garde la classe prédite si sa probabilité est d'au moins 40 %, ou
si elle a au moins 10 points d'avance sur la deuxième. Sinon, ou en cas d'erreur, la
catégorie vaut « Inconnue ». Les probabilités de chaque classe s'affichent dans la console,
et l'application ne plante jamais.

**Limite** : avec seulement 6 à 8 photos par classe, le modèle se trompe encore de temps en
temps, surtout entre un manteau et un haut, ou entre un short et un pantalon.

### Images d'entraînement

Les photos viennent d'[Unsplash](https://unsplash.com/) (libres de droits) et sont rangées
dans `ia_images/<Classe>/`.

Cliquez sur une catégorie pour afficher ses photos (dossier [`ia_images/`](ia_images)) :

<details>
<summary>📁 Haut (8 photos)</summary>

<img src="ia_images/Haut/photo_02.jpg" width="110"> <img src="ia_images/Haut/photo_05.jpg" width="110"> <img src="ia_images/Haut/photo_12.jpg" width="110"> <img src="ia_images/Haut/photo_13.jpg" width="110"> <img src="ia_images/Haut/photo_16.jpg" width="110"> <img src="ia_images/Haut/photo_20.jpg" width="110"> <img src="ia_images/Haut/photo_24.jpg" width="110"> <img src="ia_images/Haut/photo_29.jpg" width="110">

</details>

<details>
<summary>📁 Pantalon (7 photos)</summary>

<img src="ia_images/Pantalon/photo_06.jpg" width="110"> <img src="ia_images/Pantalon/photo_08.jpg" width="110"> <img src="ia_images/Pantalon/photo_09.jpg" width="110"> <img src="ia_images/Pantalon/photo_10.jpg" width="110"> <img src="ia_images/Pantalon/photo_11.jpg" width="110"> <img src="ia_images/Pantalon/photo_18.jpg" width="110"> <img src="ia_images/Pantalon/photo_22.jpg" width="110">

</details>

<details>
<summary>📁 Short (6 photos)</summary>

<img src="ia_images/Short/photo_04.jpg" width="110"> <img src="ia_images/Short/photo_07.jpg" width="110"> <img src="ia_images/Short/photo_15.jpg" width="110"> <img src="ia_images/Short/photo_23.jpg" width="110"> <img src="ia_images/Short/photo_25.jpg" width="110"> <img src="ia_images/Short/photo_26.jpg" width="110">

</details>

<details>
<summary>📁 Manteau (8 photos)</summary>

<img src="ia_images/Manteau/photo_01.jpg" width="110"> <img src="ia_images/Manteau/photo_03.jpg" width="110"> <img src="ia_images/Manteau/photo_14.jpg" width="110"> <img src="ia_images/Manteau/photo_17.jpg" width="110"> <img src="ia_images/Manteau/photo_19.jpg" width="110"> <img src="ia_images/Manteau/photo_21.jpg" width="110"> <img src="ia_images/Manteau/photo_27.jpg" width="110"> <img src="ia_images/Manteau/photo_30.jpg" width="110">

</details>

---

## Base de données Firestore

| Collection | Champs |
|------------|--------|
| `Users` (ID automatique) | `login`, `password`, `anniversaire`, `adresse`, `codePostal`, `ville` (tous des chaînes) |
| `Users/{id}/cart` | copie du vêtement ajouté (`titre`, `categorie`, `taille`, `marque`, `prix`, `image`) + `clothingId` |
| `vetements` | `titre`, `categorie`, `taille`, `marque` (chaînes), `prix` (double, en dirhams MAD), `image` (chaîne : URL ou image encodée en base64) |

Les images des vêtements ajoutés depuis l'application sont enregistrées en base64
directement dans Firestore.

---

## Design

Je voulais que LUMA ressemble à un vrai site de mode, sobre et élégant : fond crème, texte
noir, lignes fines, titres en majuscules espacées et boutons noirs à angles droits. Pour
rendre l'application plus vivante, j'ai ajouté des effets 3D faits uniquement avec Flutter,
sans bibliothèque externe :

- sur la page Acheter, les cartes des vêtements s'inclinent en 3D quand on passe la souris dessus (les lignes du panier restent fixes, pour pouvoir cliquer facilement sur la croix) ;
- les changements de page se font avec un fondu, un léger zoom et une rotation 3D ;
- la photo « vole » de la liste vers la page détail (animation Hero), puis pivote en 3D ;
- la carte de connexion flotte doucement ;
- les vêtements apparaissent en cascade (page Acheter et panier), et le total du panier s'anime quand il change.

Tout le thème (couleurs, typographie, boutons) est regroupé dans `lib/theme/app_theme.dart`.
L'onglet actif de la barre du bas est en orange vif pour bien le distinguer des autres.

---

## Architecture du code

```
lib/
├── main.dart                  point d'entrée : Firebase, Provider, thème, langue française
├── firebase_options.dart      configuration Firebase (web)
├── models/                    AppUser, Clothing, CartItem (conversion Firestore <-> Dart)
├── services/                  accès Firestore (auth, vêtements, panier, profil) + IA
├── providers/                 SessionProvider : utilisateur connecté
├── screens/                   une page par User Story
├── widgets/                   composants réutilisables (cartes, image, transitions 3D…)
├── utils/                     formatage des prix en dirhams
└── theme/                     couleurs, typographie et styles
web/index.html                 chargement de TensorFlow.js + Teachable Machine
ia_images/                     images utilisées pour entraîner le modèle d'IA
test/                          tests unitaires
```

---

## Choix techniques

- J'utilise Provider pour garder l'utilisateur connecté et le partager entre les pages.
- La liste des vêtements et le panier utilisent des StreamBuilder sur Firestore : tout se met
  à jour en temps réel, et les cas chargement, erreur et liste vide sont gérés.
- Les écrans ne parlent jamais directement à Firestore : tout passe par des services.
- Chaque accès à la base est protégé par un try/catch, donc pas d'exception non gérée.
- Toute l'application est écrite en Flutter (Dart). Le seul morceau de JavaScript est un
  petit script dans `web/index.html` qui charge mon modèle Teachable Machine (Teachable
  Machine fournit son modèle pour le web sous forme de bibliothèque JavaScript, basée sur
  TensorFlow.js). Mon code Dart l'appelle grâce à `dart:js_interop`
  (`tm_classifier_web.dart`).
- L'application est en français, y compris le calendrier de l'anniversaire dans le profil.

---

## Difficultés rencontrées


- **Seuil de l'IA** : au début, le seuil était à 50 %, et un vrai pantalon reconnu à 46,9 %
  s'affichait « Inconnue ». Je l'ai baissé à 40 % et j'ai ajouté la règle des 10 points
  d'avance.
- **Peu de photos** : avec 6 à 8 photos par classe, le modèle confond parfois manteau et
  haut, ou short et pantalon.


## Amélioration possible

- Ajouter beaucoup plus de photos d'entraînement par classe, et éventuellement d'autres
  catégories (robes, chaussures…).


---

## Ressources utilisées

- [Flutter](https://flutter.dev/) et [FlutterFire](https://firebase.google.com/docs/flutter/setup?hl=fr&platform=web)
  (`firebase_core`, `cloud_firestore`), plus `flutter_localizations` pour le français
- [provider](https://pub.dev/packages/provider), [image_picker](https://pub.dev/packages/image_picker)
- [Teachable Machine](https://teachablemachine.withgoogle.com/) et
  [TensorFlow.js](https://www.tensorflow.org/js)
- Photos d'entraînement : [Unsplash](https://unsplash.com/) (licence libre)

---
C

## Dépôt Git

Lien du dépôt : https://github.com/RIM0354/LUMAflutter
