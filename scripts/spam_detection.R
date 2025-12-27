# ============================================================
# PROJET : Email Spam Detection
# SCRIPT : spam_detection.R
# ============================================================

# -------------------------------
# 1. Chargement de l'environnement
# -------------------------------
rm(list = ls())
gc()

library(tidyverse)
library(tm)
library(SnowballC)
library(wordcloud)
library(RColorBrewer)
library(caret)
library(e1071)

set.seed(123)

cat("✅ Packages chargés\n")

# -------------------------------
# 2. Chargement des données
# -------------------------------
df <- read.csv(
  "data/mail_data.csv",
  stringsAsFactors = FALSE,
  encoding = "latin1"
)

# Nettoyage colonnes (dataset classique spam.csv)
colnames(df)[1:2] <- c("Category", "Message")
df <- df[, c("Category", "Message")]
df <- df[!duplicated(df), ]

df$Spam <- ifelse(df$Category == "spam", 1, 0)

cat("📂 Données chargées :", nrow(df), "emails\n")

# -------------------------------
# 3. Exploration rapide
# -------------------------------
cat("\n📊 Répartition :\n")
print(table(df$Category))

# -------------------------------
# 4. Création du corpus
# -------------------------------
corpus <- Corpus(VectorSource(df$Message))

corpus <- tm_map(corpus, content_transformer(tolower))
corpus <- tm_map(corpus, removePunctuation)
corpus <- tm_map(corpus, removeNumbers)
corpus <- tm_map(corpus, removeWords, stopwords("english"))
corpus <- tm_map(corpus, stemDocument)
corpus <- tm_map(corpus, stripWhitespace)

cat("🧹 Corpus nettoyé\n")

# -------------------------------
# 5. Matrice Termes-Documents
# -------------------------------
dtm <- DocumentTermMatrix(corpus)

# Supprimer mots rares
dtm <- removeSparseTerms(dtm, 0.99)

cat("📐 DTM créée :", nrow(dtm), "documents /",
    ncol(dtm), "termes\n")

# -------------------------------
# 6. Séparation Train / Test
# -------------------------------
index <- createDataPartition(df$Spam, p = 0.8, list = FALSE)

dtm_train <- dtm[index, ]
dtm_test  <- dtm[-index, ]

train_labels <- df$Spam[index]
test_labels  <- df$Spam[-index]

# Conversion pour Naive Bayes
convert_counts <- function(x) {
  x <- ifelse(x > 0, "Yes", "No")
}

dtm_train_nb <- apply(dtm_train, 2, convert_counts)
dtm_test_nb  <- apply(dtm_test, 2, convert_counts)

cat("✂️ Données séparées (80% / 20%)\n")

# -------------------------------
# 7. Entraînement du modèle
# -------------------------------
model_nb <- naiveBayes(
  x = dtm_train_nb,
  y = as.factor(train_labels),
  laplace = 1
)

cat("🤖 Modèle Naive Bayes entraîné\n")

# -------------------------------
# 8. Prédictions & Évaluation
# -------------------------------
predictions <- predict(model_nb, dtm_test_nb)

conf_mat <- confusionMatrix(
  predictions,
  as.factor(test_labels)
)

print(conf_mat)

# -------------------------------
# 9. Sauvegarde du modèle
# -------------------------------
saveRDS(model_nb, "output/spam_detector_model.rds")
saveRDS(dtm, "output/corpus_terms.rds")

cat("💾 Modèle sauvegardé dans output/\n")

# -------------------------------
# 10. Visualisations
# -------------------------------

# Distribution Spam / Ham
png("output/distribution_spam_ham.png", 800, 600)
pie(
  table(df$Category),
  col = c("#66C2A5", "#FC8D62"),
  main = "Distribution Spam vs Ham"
)
dev.off()

# Wordcloud Spam
spam_corpus <- Corpus(VectorSource(df$Message[df$Spam == 1]))
spam_corpus <- tm_map(spam_corpus, content_transformer(tolower))
spam_corpus <- tm_map(spam_corpus, removePunctuation)
spam_corpus <- tm_map(spam_corpus, removeNumbers)
spam_corpus <- tm_map(spam_corpus, removeWords, stopwords("english"))

png("output/wordcloud_spam.png", 800, 600)
wordcloud(
  spam_corpus,
  max.words = 100,
  colors = brewer.pal(8, "Dark2"),
  random.order = FALSE
)
title("Mots les plus fréquents dans les spams")
dev.off()

cat("\n🎉 PROJET TERMINÉ AVEC SUCCÈS !\n")
