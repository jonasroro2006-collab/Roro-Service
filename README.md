# Roro Service

Application web de Roro Service : catalogue de prestations, demandes et devis, boutique avec panier et commandes, chat privé avec pièces jointes et appels audio/vidéo, assistant de questions, et version installable sur téléphone (PWA et application Android).

## Fonctionnalités

**Côté client**
- Inscription, connexion et récupération du mot de passe par lien sécurisé valable une heure.
- Demandes de service avec description, budget indicatif, délai souhaité et pièce jointe.
- Acceptation d’un devis, puis paiement par Wave ou MTN MoMo ; l’envoi du reçu se fait dans le chat.
- Boutique avec recherche, filtres, panier, commandes et demande de prix dans le chat.
- Chat privé avec messages, fichiers, vocaux et appels audio/vidéo (WebRTC).
- Profil, changement de mot de passe, thème clair ou sombre.

**Côté administrateur**
- Tableau de bord, demandes et devis, clients (coordonnées et suspension), commandes.
- Gestion des prestations et du catalogue (prix, promotions, stock, photos, mise en avant).
- Messages reçus depuis le formulaire de contact.

**Hors connexion et mobile**
- Installation sur l’écran d’accueil (Android et iPhone) ; page d’information si la connexion manque.
- Application Android (WebView) avec téléchargements, enregistrement vocal et appels.

## Technologies

Python 3.12 et Flask 3.1, SQLite (PostgreSQL recommandé pour une exploitation multi-clients), gabarits Jinja2, JavaScript sans framework, service worker, WebRTC, projet Android Studio (Gradle 8.11.1, AGP 8.9.1, SDK 35).

## Démarrage local

**Windows (PowerShell)**

```powershell
py -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
Copy-Item .env.example .env
```

Ouvrez `.env` et renseignez au minimum `FLASK_SECRET_KEY`, `ADMIN_EMAIL` et `ADMIN_PASSWORD` (12 caractères minimum). Puis lancez :

```powershell
py app.py
```

Ouvrez ensuite http://127.0.0.1:5000.

**macOS / Linux**

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
python app.py
```

Le premier lancement crée la base SQLite, les tables, les prestations de départ, les rubriques du catalogue et le compte administrateur.

## Variables d’environnement

| Variable | Rôle |
|---|---|
| `FLASK_SECRET_KEY` | Clé de session. Obligatoire en production. |
| `DATABASE_PATH` | Fichier SQLite (défaut : `instance/app.sqlite`). |
| `UPLOADS_PATH` | Dossier des pièces jointes (défaut : `instance/uploads`). |
| `ADMIN_EMAIL`, `ADMIN_PASSWORD` | Compte administrateur créé au premier lancement. |
| `APP_NAME`, `PROVIDER_NAME`, `PROVIDER_PHONE`, `WHATSAPP_NUMBER`, `PROVIDER_EMAIL`, `CITY` | Identité affichée sur le site. |
| `WAVE_CHECKOUT_URL`, `WAVE_MERCHANT_PHONE`, `WAVE_MERCHANT_NAME` | Paiement Wave. |
| `MTN_MOMO_MERCHANT_URL`, `MTN_MERCHANT_PHONE` | Paiement MTN MoMo. |
| `RESEND_API_KEY`, `RESEND_FROM` | Courriels de récupération (recommandé). |
| `MAIL_SERVER`, `MAIL_PORT`, `MAIL_USERNAME`, `MAIL_PASSWORD`, `MAIL_FROM` | Solution de secours par SMTP. |
| `OPENAI_API_KEY`, `OPENAI_MODEL` | Assistant enrichi par l’IA. Sans clé, la FAQ locale répond. |

Le fichier `.env` ne doit jamais être publié : il est exclu par `.gitignore`.

## Tests

```powershell
.\.venv\Scripts\python.exe -m unittest discover -s tests -v
```

La suite compte 29 tests : parcours publics, accès par rôle, paiement et devis, sécurité des téléversements, réinitialisation du mot de passe, en-têtes de sécurité, assistant et pages d’erreur. Les tests utilisent une base et un dossier temporaires : ils n’écrivent rien dans le projet.

## Déploiement sur Render

1. Créez un dépôt GitHub privé et poussez le code (le script `publier.ps1` ou `publier.cmd` fait le commit et l’envoi).
2. Sur Render, choisissez **New > Blueprint** et sélectionnez le dépôt. Le fichier `render.yaml` configure le service.
3. Renseignez les variables secrètes : `ADMIN_EMAIL`, `ADMIN_PASSWORD`, `RESEND_API_KEY` (ou `MAIL_PASSWORD`), et `OPENAI_API_KEY` si l’assistant IA est souhaité.
4. Vérifiez que `https://<votre-service>.onrender.com/healthz` répond `{"status": "ok"}`.
5. Connectez-vous avec le compte administrateur et renseignez le catalogue réel (prix, photos, stock).

**Avant les premières vraies demandes**, lisez la section « Limites connues ».

## Sécurité en place

- Mots de passe hachés ; connexion limitée à 5 échecs par adresse e-mail et adresse IP sur 15 minutes.
- Session révoquée immédiatement pour un compte suspendu ; cookies `HttpOnly`, `SameSite=Lax`, `Secure` en production.
- Protection CSRF sur tous les formulaires et requêtes d’écriture.
- Politique de contenu stricte : scripts autorisés seulement par nonce, aucune ressource externe.
- Pièces jointes : type déterminé par l’extension et vérifié sur le contenu (images, PDF), taille limitée, fichiers servis dans un bac à sable.
- Lien de réinitialisation à usage unique, valable une heure.
- Redirections limitées aux chemins internes ; messages d’erreur identiques qu’un compte existe ou non.
- Pages privées jamais mises en cache ; le service worker ne met en cache que les ressources statiques.

## Limites connues

- **Stockage sur Render** : le disque du plan gratuit est éphémère. Les pièces jointes, les photos produits et la base SQLite peuvent être effacés à un redéploiement. Pour une exploitation réelle, passez à un disque persistant ou à PostgreSQL avec un stockage de fichiers dédié.
- **Stock** : les quantités commandées ne décrémentent pas automatiquement le stock.
- **Paiements** : ils restent manuels (lien ou QR code, puis envoi du reçu). Aucun paiement n’est confirmé automatiquement.
- **Modèle IA** : vérifiez que `OPENAI_MODEL` existe sur votre compte OpenAI. En cas d’échec, la FAQ locale prend le relais.
- **Limitation de débit de l’assistant** : elle est gardée en mémoire par processus. Avec plusieurs processus, elle devient moins stricte.
- **Textes légaux** : la politique de confidentialité doit être relue par un juriste. Les conditions générales de vente et la politique d’annulation restent à rédiger.

## Application Android

Le projet se trouve dans `android/`. Ouvrez-le avec Android Studio, installez la plateforme Android SDK 35, puis synchronisez Gradle. Pour générer l’APK : **Build > Build Bundle(s) / APK(s) > Build APK(s)**. Le fichier est produit dans `android/app/build/outputs/apk/debug/`. L’application ouvre le site hébergé : publiez d’abord la nouvelle version du site pour retrouver ses dernières fonctions.

Un APK ne s’installe pas sur iPhone : utilisez la version web installable depuis Safari (Partager > Sur l’écran d’accueil).

## Structure du projet

```
app.py              Application Flask : routes, sécurité, base de données, assistant
seed_data.py        Prestations et rubriques de départ
templates/          Pages Jinja2
static/             CSS, JavaScript, service worker, manifeste, images
tests/              Tests automatiques
android/            Application Android (WebView)
docs/               Documents de travail (repères de prix)
publier.ps1 / .cmd  Publication sur GitHub avec garde-fou
render.yaml         Configuration de déploiement Render
```
