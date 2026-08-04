# BirdSense AI — Jour 1 : squelette + authentification

Développeur solo, périmètre 2 semaines. Inférence IA embarquée on-device
(prévue jours 3-4) ; ce backend ne sert aucun modèle, il gère authentification,
synchronisation et dashboard.

## Backend (Django REST)

```
cd backend
python -m venv venv && source venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
docker compose up -d db          # ou une instance Postgres locale
python manage.py migrate
python manage.py createsuperuser
python manage.py runserver
```

Vérifié dans ce dossier : `manage.py check` et `makemigrations` passent sans
erreur (modèles User/Species/Observation valides). La connexion réelle à
Postgres n'a pas pu être testée dans cet environnement (pas d'instance
disponible ici) — à valider de ton côté au premier `migrate`.

Endpoints principaux :
- `POST /api/v1/auth/register/`
- `POST /api/v1/auth/login/` (retourne access + refresh JWT)
- `POST /api/v1/auth/refresh/`
- `GET  /api/v1/auth/me/`
- `GET/POST /api/v1/observations/`
- `GET /api/v1/observations/summary/`
- `GET /api/v1/species/`
- Documentation : `/api/docs/` (Swagger via drf-spectacular)

## Frontend (Flutter)

```
cd frontend
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

Ce dépôt n'a pas pu être compilé dans cet environnement (pas de SDK Flutter
disponible ici) — à vérifier avec `flutter analyze` de ton côté avant de
continuer sur les jours suivants.

Structure feature-first : `lib/features/{auth,capture,map,dashboard}`,
état géré par Riverpod, navigation par GoRouter avec redirection automatique
selon l'état de connexion.

## Ce qui est fait (jour 1)

- Authentification JWT bout en bout (register/login/refresh/me)
- Modèle de données Species/Observation conforme à l'ERD du dossier de projet
- Navigation Flutter à 3 onglets avec redirection si non connecté
- Écrans capture/carte/dashboard en placeholder, prêts à être remplis

## Prochaine étape (jours 3-4)

Intégration TFLite dans `capture_screen.dart` : chargement des 3 modèles
pré-entraînés (détection YOLO, classification d'espèce, classification audio)
et affichage des bounding boxes sur l'image capturée.
