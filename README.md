# -SpringBash

> **TP 14 – Automatisation et Déploiement Spring Boot avec Bash**  
> Cours : Développement JakartaEE · Spring Boot · ENS

Application Spring Boot REST (gestion d'étudiants) déployable entièrement via des scripts Bash — sans IDE, dans un esprit DevOps et déploiement continu.

---

##  Table des matières

- [Aperçu](#-aperçu)
- [Technologies utilisées](#-technologies-utilisées)
- [Structure du projet](#-structure-du-projet)
- [Prérequis](#-prérequis)
- [Installation](#-installation)
- [Scripts Bash](#-scripts-bash)
- [API REST](#-api-rest)
- [Accès H2 Console](#-accès-h2-console)
- [Compétences acquises](#-compétences-acquises)

---

##  Aperçu

Ce projet illustre le **cycle de vie complet** d'une application Spring Boot :

```
Code Java  →  mvn package  →  JAR exécutable  →  Déploiement Bash  →  Supervision
```

L'application expose une API REST CRUD pour gérer des étudiants, persistés en base H2 en mémoire. Les scripts Bash automatisent le build, le lancement, l'arrêt, la supervision des logs et le healthcheck.

---

##  Technologies utilisées

| Technologie | Rôle |
|---|---|
| **Spring Boot 3.x** | Framework Java autonome |
| **Spring Data JPA** | Accès base de données |
| **H2 Database** | Base de données en mémoire |
| **Lombok** | Réduction du boilerplate Java |
| **Maven** | Build et gestion des dépendances |
| **Bash** | Automatisation du déploiement |
| **Spring Actuator** | Supervision et healthcheck |

---

##  Structure du projet

```
ens-springbash/
├── src/
│   └── main/
│       ├── java/ma/ens/springbash/
│       │   ├── SpringbashApplication.java
│       │   ├── controller/
│       │   │   └── EtudiantController.java
│       │   ├── model/
│       │   │   └── Etudiant.java
│       │   ├── repository/
│       │   │   └── EtudiantRepository.java
│       │   └── service/
│       │       └── EtudiantService.java
│       └── resources/
│           ├── application.properties
│           └── data.sql
├── scripts/
│   ├── run.sh          ← Démarre l'application
│   ├── stop.sh         ← Arrête l'application
│   ├── logs.sh         ← Consulte les logs
│   ├── deploy.sh       ← Compile et déploie le JAR
│   └── healthcheck.sh  ← Vérifie la disponibilité
├── logs/               ← Généré automatiquement
├── pom.xml
└── README.md
```

---

##  Prérequis

Vérifier que les outils suivants sont installés :

```bash
java -version    # Java 17 ou supérieur
mvn -version     # Maven 3.8+
curl --version   # pour les scripts healthcheck
```

---

##  Installation

### 1. Cloner le projet

```bash
git clone https://github.com/votre-username/ens-springbash.git
cd ens-springbash
```

### 2. Créer le dossier de logs

```bash
mkdir -p logs
```

### 3. Donner les permissions d'exécution aux scripts

```bash
chmod +x scripts/*.sh
```

---

##  Scripts Bash

### `run.sh` — Démarrer l'application

Lance Spring Boot en arrière-plan via `nohup`. Sauvegarde le PID et redirige les logs.

```bash
./scripts/run.sh
```

```
Démarrage de ENS-SpringBash...
   Port    : 8085
   Logs    : /path/to/logs/app.log
 Application démarrée (PID : 12345)
   Accès : http://localhost:8085/api/etudiants
```

> **Concepts Bash** : `nohup`, `&`, `$!`, redirections `>` et `2>&1`

---

### `stop.sh` — Arrêter l'application

Arrête proprement le processus via SIGTERM, puis SIGKILL si nécessaire.

```bash
./scripts/stop.sh
```

```
 Arrêt de ENS-SpringBash...
   PID trouvé dans logs/app.pid : 12345
 Processus 12345 arrêté.
```

> **Concepts Bash** : `ps aux`, `grep`, `awk`, `kill -15 / -9`, conditions `[ -z ]`

---

### `logs.sh` — Consulter les logs

Affiche les dernières lignes du fichier de logs ou suit en temps réel.

```bash
./scripts/logs.sh           # 50 dernières lignes (défaut)
./scripts/logs.sh 100       # 100 dernières lignes
./scripts/logs.sh -f        # suivi temps réel (Ctrl+C pour quitter)
```

> **Concepts Bash** : `tail -n`, `tail -f`, paramètres positionnels `$1`, `$2`

---

### `deploy.sh` — Compiler et déployer

Compile le projet Maven, génère le JAR et le lance directement.

```bash
./scripts/deploy.sh
```

```
Compilation du projet (Maven clean package)...
 Compilation réussie. Recherche du JAR...
   JAR trouvé : springbash-0.0.1-SNAPSHOT.jar
 Déploiement en cours...
 Déploiement terminé (PID : 23456)
```

> **Concepts Bash** : `mvn clean package -DskipTests`, `java -jar`, `$?` (code retour)

---

### `healthcheck.sh` — Vérifier la disponibilité

Teste la disponibilité du service via l'endpoint Actuator, avec plusieurs tentatives.

```bash
./scripts/healthcheck.sh
```

```
 Vérification de santé du service ENS-SpringBash
   Tentative 1/5...
Service opérationnel (HTTP 200)
{
  "status": "UP",
  "components": { ... }
}
```

> **Concepts Bash** : `curl -s`, boucle `for`, code HTTP avec `-w "%{http_code}"`

---

### Bonus — Archiver les logs

```bash
tar -czf logs_$(date +%Y%m%d_%H%M%S).tar.gz logs/
```

### Bonus — Déploiement distant via SSH

```bash
scp target/springbash-*.jar user@serveur:/opt/apps/springbash.jar
ssh user@serveur "java -jar /opt/apps/springbash.jar &"
```

---

##  API REST

**Base URL** : `http://localhost:8085/api/etudiants`

| Méthode | Endpoint | Description |
|---|---|---|
| `GET` | `/etudiants` | Lister tous les étudiants |
| `GET` | `/etudiants/{id}` | Récupérer un étudiant par ID |
| `POST` | `/etudiants` | Créer un nouvel étudiant |
| `PUT` | `/etudiants/{id}` | Mettre à jour un étudiant |
| `DELETE` | `/etudiants/{id}` | Supprimer un étudiant |
| `GET` | `/etudiants/filiere/{filiere}` | Filtrer par filière |

### Exemples cURL

```bash
# Lister tous les étudiants
curl http://localhost:8085/api/etudiants

# Créer un étudiant
curl -X POST http://localhost:8085/api/etudiants \
  -H "Content-Type: application/json" \
  -d '{
    "nom": "Tazi",
    "prenom": "Mehdi",
    "email": "m.tazi@ens.ma",
    "filiere": "Informatique",
    "anneeInscription": 2024
  }'

# Récupérer un étudiant par ID
curl http://localhost:8085/api/etudiants/1

# Mettre à jour
curl -X PUT http://localhost:8085/api/etudiants/1 \
  -H "Content-Type: application/json" \
  -d '{"nom":"Tazi","prenom":"Mehdi","email":"m.tazi@ens.ma","filiere":"Réseaux","anneeInscription":2024}'

# Supprimer
curl -X DELETE http://localhost:8085/api/etudiants/1

# Filtrer par filière
curl http://localhost:8085/api/etudiants/filiere/Informatique
```

---

##  Accès H2 Console

La console web H2 est disponible pendant l'exécution :

```
URL    : http://localhost:8085/api/h2-console
JDBC   : jdbc:h2:mem:ensdb
User   : admin
Pass   : (vide)
```

---

##  Actuator Health

```bash
curl http://localhost:8085/actuator/health
```

```json
{
  "status": "UP",
  "components": {
    "db": { "status": "UP" },
    "diskSpace": { "status": "UP" }
  }
}
```

---

##  Compétences acquises

| Compétence | Description |
|---|---|
| **Automatisation Bash** | Scripts robustes et réutilisables pour le cycle de vie applicatif |
| **Gestion des processus** | `nohup`, PID, `kill`, `ps aux`, redirections de flux |
| **Supervision** | Lecture et suivi des logs avec `tail` |
| **Build Maven** | `mvn clean package`, exécution du JAR autonome |
| **REST Spring Boot** | Architecture en couches : Controller → Service → Repository |
| **DevOps** | Déploiement reproductible sans IDE, préparation CI/CD |

---

##  Les TESTS 

1. Tous les étudiants :
<img width="1903" height="200" alt="image" src="https://github.com/user-attachments/assets/b1be6745-fbf9-4c6f-bb89-0aad0d468891" />

Un étudiant par ID :

<img width="1920" height="252" alt="image" src="https://github.com/user-attachments/assets/4234bd3c-d830-4254-9062-b29ba1518320" />

3. Filtrer par filière :

<img width="1920" height="206" alt="image" src="https://github.com/user-attachments/assets/5e4329ca-3f4b-4b32-b24a-8e43c3baf51d" />

4. Console H2 :
5. 
<img width="1895" height="475" alt="image" src="https://github.com/user-attachments/assets/52a5be02-88df-40e8-84cc-1f3392307a8c" />
