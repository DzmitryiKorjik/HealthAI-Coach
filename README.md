# HealthAI Coach

## 1. Analyse du besoin

HealthAI Coach est une plateforme orientee sante et bien-etre qui centralise des donnees de nutrition, activite physique et biometrie afin de :

- collecter des sources heterogenes
- nettoyer et valider les donnees
- exposer une API REST securisee
- alimenter des dashboards et futurs modules IA

Les principales sources couvrees sont :

| Source | Origine | Format | Frequence | Usage |
| --- | --- | --- | --- | --- |
| Daily Food & Nutrition Dataset | Open Data | CSV | Mensuel | Analyse nutritionnelle |
| Diet Recommendations Dataset | Open Data | CSV / JSON | Batch | Recommandations sante |
| ExerciseDB API | API publique | JSON | Quotidienne | Catalogue d'exercices |
| Gym Members Exercise Dataset | Open Data | CSV | Batch | Profils utilisateurs |
| Fitness Tracker Dataset | Open Data | CSV | Batch | Activite et engagement |

## 2. Architecture recommandee

Architecture logique :

```text
Sources externes
  ->
Zone raw / staging
  ->
Validation et nettoyage ETL
  ->
PostgreSQL applicatif sur Neon
  ->
API REST FastAPI
  ->
Dashboard frontend + services IA
```

Separation fonctionnelle :

- `backend/` : API FastAPI, models, routers, schemas, migrations Alembic
- `Frontend/` : application frontend Vite / Vue
- `airflow/` : DAGs et orchestration ETL
- `database/` : scripts SQL d'initialisation et jeux de donnees

## 3. Stack technique

| Besoin | Technologie |
| --- | --- |
| API backend | FastAPI |
| ORM / SQL | SQLAlchemy |
| Migrations | Alembic |
| Frontend | Vue + Vite |
| Orchestration | Apache Airflow |
| Base applicative | PostgreSQL serverless sur Neon |
| Conteneurisation | Docker / Docker Compose |

## 4. Exemple de code

### Variables d'environnement minimales

Copier le fichier d'exemple :

```bash
cp .env.example .env
```

Renseigner au minimum :

```env
DATABASE_URL=postgresql://<user>:<password>@<host>.neon.tech/<dbname>?sslmode=require&channel_binding=require
SECRET_KEY=<secret-fort>
AIRFLOW_CONN_HEALTHAIM_POSTGRES=postgresql://<user>:<password>@<host>.neon.tech/<dbname>?sslmode=require&channel_binding=require
```

### Demarrage Docker standard

La conteneurisation est unifiee autour de :

- un seul `docker-compose.yml` a la racine
- un seul `Dockerfile` a la racine
- une base metier Neon conservee hors Docker

Lancement :

```bash
docker compose up -d --build
```

Services exposes :

- frontend : `http://localhost`
- backend : `http://localhost:8000`
- healthcheck : `http://localhost:8000/health`

### Demarrage avec Airflow

Airflow est optionnel et active via un profil Compose :

```bash
docker compose --profile airflow up -d --build
```

Interface :

- Airflow : `http://localhost:8080`

## 5. Optimisations possibles

- Ajouter un `.dockerignore` racine pour reduire le contexte de build
- Ajouter un reverse proxy TLS en frontal pour la production
- Externaliser les secrets via un gestionnaire dedie
- Ajouter des pipelines CI/CD pour build, tests et deployement
- Completer les healthchecks et alertes applicatives

## 6. Risques / securite

- `DATABASE_URL` doit pointer vers Neon avec TLS actif
- `SECRET_KEY` ne doit jamais rester sur une valeur par defaut
- Les identifiants Airflow par defaut doivent etre changes en environnement reel
- Les erreurs 500 peuvent declencher des alertes email si `ADMIN_EMAIL` et les variables associees sont configurees
- Le backend ajoute des en-tetes de securite HTTP via middleware

En-tetes securite exposes :

- `X-Frame-Options: DENY`
- `X-Content-Type-Options: nosniff`
- `X-XSS-Protection: 1; mode=block`
- `Strict-Transport-Security`
- `Content-Security-Policy`

## 7. Etapes de deploiement

1. Copier `.env.example` vers `.env`
2. Renseigner la vraie URL Neon dans `DATABASE_URL`
3. Renseigner un `SECRET_KEY` fort
4. Lancer `docker compose up -d --build`
5. Verifier `http://localhost:8000/health`
6. Verifier le frontend sur `http://localhost`
7. Si besoin, lancer Airflow avec `docker compose --profile airflow up -d --build`

## Notes complementaires

- Les migrations Alembic sont executees automatiquement au demarrage du backend
- La base metier n'est pas deployee dans Docker : elle reste sur Neon
- Seule la base de metadonnees Airflow est conteneurisee quand le profil `airflow` est active
- Le frontend est servi par Nginx et proxyfie les routes API vers le backend

Identifiants applicatifs par defaut :

- `admin / password`
