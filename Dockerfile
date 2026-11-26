# Règle 1 : Image de base VERSIONNÉE (jamais :latest)
FROM python:3.12-slim

# Règle 3 : Création d'un utilisateur NON PRIVILÉGIÉ (pour la sécurité)
RUN useradd --create-home --uid 10001 portail

# On se place dans le dossier /app du conteneur
WORKDIR /app

# Règle 2 : Les dépendances D'ABORD (fichier stable pour optimiser le cache)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Règle 2 : Le code source ENSUITE (fichier qui change souvent)
# --chown donne les droits de lecture à l'utilisateur 'portail'
COPY --chown=portail:portail . .

# Règle 3 : On bascule sur l'utilisateur non-root
USER portail

# Règle 4 : Un seul processus (le serveur web, pas de base de données ici)
EXPOSE 8000

# Lancement de l'application avec gunicorn
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "2", "portail:app"]