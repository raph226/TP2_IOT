TP MQTT

Résumé

Ce projet met en place un broker MQTT sécurisé sous Ubuntu (via WSL), en appliquant les bonnes pratiques de cybersécurité IoT. L’objectif est d’installer Mosquitto, d’activer l’authentification, de configurer TLS, de définir des ACL et de préparer un déploiement Docker.

Le script fourni automatise l’ensemble du processus.

Objectifs du TP

Installer un broker MQTT fonctionnel.

Comprendre les risques liés à MQTT non sécurisé.

Mettre en place l’authentification par mot de passe.

Activer le chiffrement TLS (port 8883).

Définir des ACL pour contrôler l’accès aux topics.

Tester les protections mises en place.

Préparer un environnement Docker Compose.

Fonctionnement du script
Le script réalise automatiquement les étapes suivantes :

Installation des dépendances
Mise à jour du système.

Installation de Docker, Docker Compose, Mosquitto et des outils MQTT.

Installation du broker Mosquitto
Ajout du PPA officiel.

Installation de Mosquitto et activation du service.

Configuration du broker
Le script génère un fichier mosquitto.conf propre contenant :

allow_anonymous false

password_file /etc/mosquitto/passwd

Listener MQTT standard (1883)

Listener TLS (8883)

Chemins des certificats

Fichier ACL

Authentification
Création d’un utilisateur MQTT (user1).

Permissions correctes sur le fichier passwd.

Sécurisation TLS
Génération d’un certificat auto-signé.

Permissions strictes sur la clé privée.

ACL
Définition des droits par utilisateur :

user1 peut lire/écrire sur test/#

Lecture seule sur maison/temperature

Redémarrage du service
Le script redémarre Mosquitto avec la configuration sécurisée.

Préparation Docker
Création d’un dossier mqtt-docker.

Copie du fichier de configuration.

Génération d’un docker-compose.yml minimal.

Tests à effectuer
Une fois le script exécuté, les tests suivants permettent de valider la sécurité :

Connexion anonyme

mosquitto_pub -h localhost -t test -m "anon"

Connexion authentifiée

mosquitto_pub -p 8883 --cafile /etc/mosquitto/server.crt -u user1 -P password -t test -m "tls"

Risques si MQTT n’est pas sécurisé

Interception des messages (MITM).

Usurpation d’identité d’un capteur.

Injection de commandes malveillantes.

Attaques DoS via publications massives.

Fuite de données sensibles.
