# BirdSense AI

Application mobile de recensement des oiseaux, conçue pour identifier les espèces directement sur le téléphone, même sans réseau. Client Flutter et API Django REST.

![CI](https://github.com/Elhadj220/birdsense-ai/actions/workflows/build.yml/badge.svg)

> **Prototype en cours.** L'authentification et l'API sont terminées. La reconnaissance d'espèces, la carte et le tableau de bord mobile ne sont pas encore développés.

| Composant | État |
|---|---|
| API : comptes, observations, espèces, synthèse | Terminée et testée |
| Mobile : connexion, session, navigation | Terminé |
| Mobile : capture photo et audio, reconnaissance TFLite | À faire |
| Mobile : carte des observations, tableau de bord, export CSV | À faire |

## Architecture

La reconnaissance est prévue sur l'appareil : le serveur ne fait tourner aucun modèle, il authentifie les utilisateurs et conserve leurs observations.

```
frontend/lib/
├── core/        Client HTTP, stockage sécurisé des jetons, navigation
└── features/    auth, capture, map, dashboard
backend/apps/
├── accounts/      Utilisateurs et rôles, JWT
└── observations/  Espèces et observations
```

Flutter utilise Riverpod pour l'état, GoRouter pour la navigation et Dio pour le réseau.

## Lancer l'API

```bash
cd backend
docker compose up          # API et PostgreSQL, http://localhost:8000/api/docs/
```

Ou sans Docker, avec SQLite :

```bash
python -m venv venv
source venv/bin/activate   # Windows : venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env
python manage.py migrate
python manage.py runserver
```

Tests : `python manage.py test apps`

| Méthode | URL |
|---|---|
| POST | `/api/v1/auth/register/`, `/api/v1/auth/login/`, `/api/v1/auth/refresh/` |
| GET | `/api/v1/auth/me/` |
| GET, POST | `/api/v1/observations/` |
| GET, PUT, PATCH, DELETE | `/api/v1/observations/{id}/` |
| GET | `/api/v1/observations/summary/`, `/api/v1/species/` |

## Lancer l'application

```bash
cd frontend
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

`10.0.2.2` désigne l'ordinateur vu depuis l'émulateur Android. Les comptes se créent pour l'instant par l'API.

## Licence

[MIT](LICENSE)
