library(tidyverse)
library(tm)
library(SnowballC)
library(caret)
library(e1071)

set.seed(123)

# Charger les données
df <- read.csv("data/mail_data.csv", stringsAsFactors = FALSE, encoding = "latin1")
colnames(df)[1:2] <- c("Category", "Message")
df <- df[, c("Category", "Message")]
df <- df[!duplicated(df), ]
df$Spam <- ifelse(df$Category == "spam", 1, 0)

# Corpus complet
corpus <- Corpus(VectorSource(df$Message))
corpus <- tm_map(corpus, content_transformer(tolower))
corpus <- tm_map(corpus, removePunctuation)
corpus <- tm_map(corpus, removeNumbers)
corpus <- tm_map(corpus, removeWords, stopwords("english"))
corpus <- tm_map(corpus, stemDocument)
corpus <- tm_map(corpus, stripWhitespace)

# Document-Term Matrix
dtm <- DocumentTermMatrix(corpus)
dtm <- removeSparseTerms(dtm, 0.99)

# Séparer train / test
index <- createDataPartition(df$Spam, p = 0.8, list = FALSE)
dtm_train <- dtm[index, ]
dtm_test  <- dtm[-index, ]
train_labels <- df$Spam[index]
test_labels  <- df$Spam[-index]

# Conversion pour Naive Bayes
convert_counts <- function(x) { ifelse(x > 0, "Yes", "No") }
dtm_train_nb <- apply(dtm_train, 2, convert_counts)
dtm_test_nb  <- apply(dtm_test, 2, convert_counts)

# Entraîner modèle
model_nb <- naiveBayes(x = dtm_train_nb, y = as.factor(train_labels), laplace = 1)

# Sauvegarder objets
saveRDS(model_nb, "output/spam_detector_model.rds")
saveRDS(dtm, "output/corpus_terms.rds")
saveRDS(df, "output/df_clean.rds")
