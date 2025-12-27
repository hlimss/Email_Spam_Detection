# ============================================================
# PROJET : Email Spam Detection
# FICHIER : 00_setup.R
# RÔLE   : Installation et chargement des packages nécessaires
# ============================================================

# -------------------------------
# 1. Nettoyage de l'environnement
# -------------------------------
rm(list = ls())
gc()

# -------------------------------
# 2. Définition des packages requis
# -------------------------------
required_packages <- c(
  "tidyverse",      # Manipulation & visualisation de données
  "tm",             # Text Mining
  "SnowballC",      # Stemming
  "wordcloud",      # Nuages de mots
  "RColorBrewer",   # Palettes de couleurs
  "caret",          # Machine Learning
  "e1071"           # Naive Bayes
)

# -------------------------------
# 3. Fonction d'installation auto
# -------------------------------
install_missing_packages <- function(packages) {
  installed <- rownames(installed.packages())
  missing_packages <- setdiff(packages, installed)
  
  if (length(missing_packages) > 0) {
    message("📦 Installation des packages manquants : ",
            paste(missing_packages, collapse = ", "))
    install.packages(missing_packages, dependencies = TRUE)
  } else {
    message("✅ Tous les packages sont déjà installés.")
  }
}

# -------------------------------
# 4. Installation des packages
# -------------------------------
install_missing_packages(required_packages)

# -------------------------------
# 5. Chargement des packages
# -------------------------------
invisible(
  lapply(required_packages, function(pkg) {
    suppressPackageStartupMessages(
      library(pkg, character.only = TRUE)
    )
  })
)

# -------------------------------
# 6. Vérification finale
# -------------------------------
cat("\n✅ Environnement R prêt pour le projet Email Spam Detection\n")
cat("📁 Dossier courant :", getwd(), "\n")
