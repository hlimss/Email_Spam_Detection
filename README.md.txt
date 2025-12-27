# 🛡️ Email Spam Detection

Application Shiny interactive pour la détection automatique de spam utilisant le Machine Learning (Naive Bayes).

![R](https://img.shields.io/badge/R-276DC3?style=for-the-badge&logo=r&logoColor=white)
![Shiny](https://img.shields.io/badge/Shiny-blue?style=for-the-badge&logo=RStudio&logoColor=white)
![Machine Learning](https://img.shields.io/badge/Machine%20Learning-FF6F00?style=for-the-badge&logo=tensorflow&logoColor=white)

## 📋 Table des matières

- [Aperçu](#aperçu)
- [Fonctionnalités](#fonctionnalités)
- [Technologies utilisées](#technologies-utilisées)
- [Installation](#installation)
- [Utilisation](#utilisation)
- [Structure du projet](#structure-du-projet)
- [Captures d'écran](#captures-décran)
- [Performance du modèle](#performance-du-modèle)
- [Auteurs](#auteurs)

## 🎯 Aperçu

Ce projet implémente un système de détection de spam basé sur l'algorithme **Naive Bayes**. L'application permet de classifier automatiquement des emails en tant que spam ou ham (légitime) avec une interface utilisateur moderne et intuitive développée avec Shiny.

## ✨ Fonctionnalités

- 🔍 **Détection en temps réel** : Testez instantanément si un email est spam ou légitime
- 📊 **Statistiques interactives** : Visualisations dynamiques avec Plotly
- ☁️ **Nuages de mots** : Analyse visuelle des termes les plus fréquents
- 📈 **Analyse de données** : Exploration complète du dataset
- 💯 **Probabilités détaillées** : Affichage des scores de confiance
- 🎨 **Interface moderne** : Design responsive et intuitif

## 🛠️ Technologies utilisées

- **R** (version ≥ 4.0)
- **Shiny** & **shinydashboard** : Interface web interactive
- **tm** : Text Mining et traitement du texte
- **e1071** : Implémentation de Naive Bayes
- **caret** : Machine Learning framework
- **plotly** : Visualisations interactives
- **DT** : Tables de données interactives
- **wordcloud** : Génération de nuages de mots

## 📦 Installation

### Prérequis

Assurez-vous d'avoir R installé sur votre machine (version ≥ 4.0).

### Étape 1 : Cloner le dépôt

```bash
git clone https://github.com/hlimss/email-spam-detection.git
cd email-spam-detection
```

### Étape 2 : Installer les dépendances

Ouvrez R ou RStudio et exécutez :

```r
# Installation des packages nécessaires
source("00_setup.R")
```

Ou manuellement :

```r
install.packages(c(
  "tidyverse", "tm", "SnowballC", "wordcloud", 
  "RColorBrewer", "caret", "e1071", "shiny", 
  "shinydashboard", "DT", "plotly"
))
```

### Étape 3 : Préparer les données

```r
# Entraîner le modèle (si pas déjà fait)
source("spam_detection.R")
```

Cela va :
- Charger et nettoyer les données
- Créer le corpus et la matrice termes-documents
- Entraîner le modèle Naive Bayes
- Sauvegarder les objets nécessaires dans le dossier `output/`

## 🚀 Utilisation

### Lancer l'application

```r
# Dans R ou RStudio
shiny::runApp("app.R")
```

Ou dans RStudio : Ouvrez `app.R` et cliquez sur **"Run App"**.

L'application s'ouvrira dans votre navigateur par défaut.

### Tester la détection

1. Naviguez vers l'onglet **"🔍 Détecteur"**
2. Entrez le texte d'un email dans la zone de texte
3. Cliquez sur **"🔎 Analyser"**
4. Consultez les résultats avec les probabilités

### Exemples de test

**SPAM :**
```
URGENT! You have won $1,000,000! Click here now to claim your prize!
```

**HAM (légitime) :**
```
Hi John, I hope this email finds you well. Could we schedule a meeting next week?
```

## 📁 Structure du projet

```
email-spam-detection/
│
├── app.R                          # Application Shiny principale
├── 00_setup.R                     # Installation des packages
├── spam_detection.R               # Entraînement du modèle
│
├── data/
│   └── mail_data.csv             # Dataset d'emails
│
├── output/
│   ├── spam_detector_model.rds   # Modèle Naive Bayes entraîné
│   ├── corpus_terms.rds          # Termes du corpus
│   ├── df_clean.rds              # Données nettoyées
│   ├── distribution_spam_ham.png # Graphique de distribution
│   └── wordcloud_spam.png        # Nuage de mots spam
│
├── README.md                      # Documentation
└── .gitignore                     # Fichiers à ignorer
```

## 📸 Captures d'écran

### Interface principale
L'interface comporte 6 sections principales :
- 🏠 **Accueil** : Vue d'ensemble et statistiques
- 🔍 **Détecteur** : Test en temps réel
- 📊 **Statistiques** : Graphiques interactifs
- 📈 **Visualisations** : Nuages de mots
- 📋 **Données** : Exploration du dataset
- ℹ️ **À propos** : Informations sur le projet

## 📈 Performance du modèle

- **Algorithme** : Naive Bayes avec lissage de Laplace
- **Split** : 80% entraînement / 20% test
- **Prétraitement** : 
  - Conversion en minuscules
  - Suppression de la ponctuation et des nombres
  - Suppression des stop words
  - Stemming (racinisation)
  - Suppression des espaces multiples

### Métriques 

```
Accuracy: XX%
Sensitivity: XX%
Specificity: XX%
```

## 🔧 Configuration

### Modifier les paramètres du modèle

Dans `spam_detection.R`, vous pouvez ajuster :

```r
# Proportion train/test
index <- createDataPartition(df$Spam, p = 0.8, list = FALSE)

# Suppression des termes rares
dtm <- removeSparseTerms(dtm, 0.99)

# Paramètre de Laplace
model_nb <- naiveBayes(x = dtm_train_nb, y = as.factor(train_labels), laplace = 1)
```

## 🤝 Contribution

Les contributions sont les bienvenues ! N'hésitez pas à :

1. Fork le projet
2. Créer une branche pour votre fonctionnalité (`git checkout -b feature/AmazingFeature`)
3. Commit vos changements (`git commit -m 'Add some AmazingFeature'`)
4. Push vers la branche (`git push origin feature/AmazingFeature`)
5. Ouvrir une Pull Request




## 🙏 Remerciements

- Dataset : [UCI Machine Learning Repository - SMS Spam Collection](https://archive.ics.uci.edu/ml/datasets/sms+spam+collection)
- Inspiration : Projets de Text Mining et NLP



⭐ Si vous aimez ce projet, n'hésitez pas à lui donner une étoile sur GitHub !

**Made with ❤️ using R & Shiny**