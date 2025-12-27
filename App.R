# ============================================================
# INTERFACE SHINY - Email Spam Detection
# ============================================================

library(shiny)
library(shinydashboard)
library(tidyverse)
library(tm)
library(SnowballC)
library(wordcloud)
library(RColorBrewer)
library(DT)
library(plotly)
library(e1071)  # IMPORTANT: pour la fonction predict()
library(caret)

# Charger les objets sauvegardés
model_nb <- readRDS("output/spam_detector_model.rds")
dtm_reference <- readRDS("output/corpus_terms.rds")
df <- readRDS("output/df_clean.rds")

# Fonction de prédiction
predict_spam <- function(text, model, dtm_ref) {
  # Créer corpus
  test_corpus <- Corpus(VectorSource(text))
  test_corpus <- tm_map(test_corpus, content_transformer(tolower))
  test_corpus <- tm_map(test_corpus, removePunctuation)
  test_corpus <- tm_map(test_corpus, removeNumbers)
  test_corpus <- tm_map(test_corpus, removeWords, stopwords("english"))
  test_corpus <- tm_map(test_corpus, stemDocument)
  test_corpus <- tm_map(test_corpus, stripWhitespace)
  
  # DTM avec même structure que le modèle entraîné
  test_dtm <- DocumentTermMatrix(test_corpus, control = list(dictionary = Terms(dtm_ref)))
  
  # Conversion pour Naive Bayes (même format que l'entraînement)
  test_matrix <- as.matrix(test_dtm)
  test_matrix <- ifelse(test_matrix > 0, "Yes", "No")
  
  # Convertir en data.frame
  test_df <- as.data.frame(test_matrix, stringsAsFactors = FALSE)
  
  # S'assurer que toutes les colonnes sont des facteurs
  test_df[] <- lapply(test_df, as.factor)
  
  # Prédiction avec e1071::predict.naiveBayes
  pred_class <- e1071:::predict.naiveBayes(model, test_df)
  pred_prob <- e1071:::predict.naiveBayes(model, test_df, type = "raw")
  
  return(list(
    class = ifelse(as.character(pred_class) == "1", "SPAM", "HAM"),
    prob_spam = round(pred_prob[1, "1"] * 100, 2),
    prob_ham = round(pred_prob[1, "0"] * 100, 2)
  ))
}

# ============================================================
# UI
# ============================================================

ui <- dashboardPage(
  skin = "blue",
  
  # Header
  dashboardHeader(
    title = "🛡️ Spam Detector",
    titleWidth = 280
  ),
  
  # Sidebar
  dashboardSidebar(
    width = 280,
    sidebarMenu(
      menuItem("🏠 Accueil", tabName = "home", icon = icon("home")),
      menuItem("🔍 Détecteur", tabName = "detector", icon = icon("search")),
      menuItem("📊 Statistiques", tabName = "stats", icon = icon("chart-bar")),
      menuItem("📈 Visualisations", tabName = "viz", icon = icon("chart-line")),
      menuItem("📋 Données", tabName = "data", icon = icon("table")),
      menuItem("ℹ️ À propos", tabName = "about", icon = icon("info-circle"))
    )
  ),
  
  # Body
  dashboardBody(
    tags$head(
      tags$style(HTML("
        .content-wrapper { background-color: #f4f6f9; }
        .box { border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .info-box { border-radius: 8px; }
        .result-spam { 
          background: linear-gradient(135deg, #ff6b6b 0%, #ee5a6f 100%);
          color: white;
          padding: 20px;
          border-radius: 10px;
          text-align: center;
          font-size: 24px;
          font-weight: bold;
          margin: 20px 0;
        }
        .result-ham { 
          background: linear-gradient(135deg, #51cf66 0%, #40c057 100%);
          color: white;
          padding: 20px;
          border-radius: 10px;
          text-align: center;
          font-size: 24px;
          font-weight: bold;
          margin: 20px 0;
        }
        .prob-box {
          background: white;
          padding: 15px;
          border-radius: 8px;
          margin: 10px 0;
          box-shadow: 0 2px 4px rgba(0,0,0,0.08);
        }
      "))
    ),
    
    tabItems(
      # TAB 1: Accueil
      tabItem(
        tabName = "home",
        fluidRow(
          box(
            width = 12,
            title = "Bienvenue dans le Détecteur de Spam",
            status = "primary",
            solidHeader = TRUE,
            h3("🎯 Objectif du Projet"),
            p("Cette application utilise un modèle de Machine Learning (Naive Bayes) pour détecter automatiquement les emails spam."),
            
            hr(),
            
            fluidRow(
              valueBoxOutput("total_emails", width = 4),
              valueBoxOutput("spam_count", width = 4),
              valueBoxOutput("ham_count", width = 4)
            ),
            
            hr(),
            
            h4("🚀 Fonctionnalités"),
            tags$ul(
              tags$li("Détection en temps réel de spam"),
              tags$li("Visualisations interactives"),
              tags$li("Analyse statistique complète"),
              tags$li("Exploration des données")
            )
          )
        )
      ),
      
      # TAB 2: Détecteur
      tabItem(
        tabName = "detector",
        fluidRow(
          box(
            width = 12,
            title = "🔍 Testez le Détecteur de Spam",
            status = "warning",
            solidHeader = TRUE,
            
            textAreaInput(
              "email_text",
              "Entrez le texte de l'email :",
              value = "",
              placeholder = "Exemple: Congratulations! You've won a free iPhone. Click here to claim your prize now!",
              rows = 8,
              width = "100%"
            ),
            
            actionButton(
              "analyze_btn",
              "🔎 Analyser",
              class = "btn-primary btn-lg",
              style = "width: 200px; margin: 10px 0;"
            ),
            
            hr(),
            
            uiOutput("prediction_result")
          )
        )
      ),
      
      # TAB 3: Statistiques
      tabItem(
        tabName = "stats",
        fluidRow(
          box(
            width = 6,
            title = "📊 Distribution des Classes",
            status = "info",
            solidHeader = TRUE,
            plotlyOutput("pie_chart", height = "400px")
          ),
          
          box(
            width = 6,
            title = "📏 Longueur des Messages",
            status = "success",
            solidHeader = TRUE,
            plotlyOutput("length_plot", height = "400px")
          )
        ),
        
        fluidRow(
          box(
            width = 12,
            title = "🔤 Mots les plus fréquents",
            status = "primary",
            solidHeader = TRUE,
            plotlyOutput("word_freq_plot", height = "500px")
          )
        )
      ),
      
      # TAB 4: Visualisations
      tabItem(
        tabName = "viz",
        fluidRow(
          box(
            width = 6,
            title = "☁️ Nuage de mots - SPAM",
            status = "danger",
            solidHeader = TRUE,
            plotOutput("wordcloud_spam", height = "450px")
          ),
          
          box(
            width = 6,
            title = "☁️ Nuage de mots - HAM",
            status = "success",
            solidHeader = TRUE,
            plotOutput("wordcloud_ham", height = "450px")
          )
        )
      ),
      
      # TAB 5: Données
      tabItem(
        tabName = "data",
        fluidRow(
          box(
            width = 12,
            title = "📋 Dataset Complet",
            status = "primary",
            solidHeader = TRUE,
            
            selectInput(
              "filter_category",
              "Filtrer par catégorie:",
              choices = c("Tous" = "all", "Spam" = "spam", "Ham" = "ham"),
              selected = "all"
            ),
            
            DTOutput("data_table")
          )
        )
      ),
      
      # TAB 6: À propos
      tabItem(
        tabName = "about",
        fluidRow(
          box(
            width = 12,
            title = "ℹ️ À propos du Projet",
            status = "info",
            solidHeader = TRUE,
            
            h4("📧 Email Spam Detection"),
            p("Projet de détection automatique de spam utilisant le Machine Learning."),
            
            h4("🛠️ Technologies utilisées"),
            tags$ul(
              tags$li("R & Shiny - Interface interactive"),
              tags$li("Text Mining (tm) - Traitement du texte"),
              tags$li("Naive Bayes (e1071) - Modèle de classification"),
              tags$li("Caret - Machine Learning"),
              tags$li("Plotly - Visualisations interactives")
            ),
            
            h4("📊 Performance du Modèle"),
            p("Le modèle est entraîné sur 80% des données et testé sur 20%."),
            p("Algorithme: Naive Bayes avec lissage de Laplace")
          )
        )
      )
    )
  )
)

# ============================================================
# SERVER
# ============================================================

server <- function(input, output, session) {
  
  # Value Boxes
  output$total_emails <- renderValueBox({
    valueBox(
      nrow(df),
      "Total Emails",
      icon = icon("envelope"),
      color = "blue"
    )
  })
  
  output$spam_count <- renderValueBox({
    valueBox(
      sum(df$Spam == 1),
      "Spam",
      icon = icon("ban"),
      color = "red"
    )
  })
  
  output$ham_count <- renderValueBox({
    valueBox(
      sum(df$Spam == 0),
      "Ham (Légitimes)",
      icon = icon("check"),
      color = "green"
    )
  })
  
  # Prédiction
  prediction <- eventReactive(input$analyze_btn, {
    req(input$email_text)
    
    if (nchar(trimws(input$email_text)) == 0) {
      return(NULL)
    }
    
    predict_spam(input$email_text, model_nb, dtm_reference)
  })
  
  output$prediction_result <- renderUI({
    result <- prediction()
    
    if (is.null(result)) {
      return(
        div(
          class = "alert alert-info",
          icon("info-circle"),
          " Entrez un texte et cliquez sur Analyser"
        )
      )
    }
    
    if (result$class == "SPAM") {
      div(
        div(class = "result-spam", 
            icon("exclamation-triangle"), " SPAM DÉTECTÉ"
        ),
        div(class = "prob-box",
            h4("Probabilités:"),
            p(strong("Spam: "), paste0(result$prob_spam, "%")),
            p(strong("Ham: "), paste0(result$prob_ham, "%"))
        )
      )
    } else {
      div(
        div(class = "result-ham", 
            icon("check-circle"), " EMAIL LÉGITIME"
        ),
        div(class = "prob-box",
            h4("Probabilités:"),
            p(strong("Ham: "), paste0(result$prob_ham, "%")),
            p(strong("Spam: "), paste0(result$prob_spam, "%"))
        )
      )
    }
  })
  
  # Pie Chart
  output$pie_chart <- renderPlotly({
    data <- data.frame(
      Category = c("Ham", "Spam"),
      Count = c(sum(df$Spam == 0), sum(df$Spam == 1))
    )
    
    plot_ly(data, labels = ~Category, values = ~Count, type = 'pie',
            marker = list(colors = c('#51cf66', '#ff6b6b'))) %>%
      layout(title = "")
  })
  
  # Length Plot
  output$length_plot <- renderPlotly({
    df$Length <- nchar(df$Message)
    
    plot_ly(df, x = ~Category, y = ~Length, type = 'box',
            color = ~Category, colors = c('#51cf66', '#ff6b6b')) %>%
      layout(yaxis = list(title = "Nombre de caractères"),
             xaxis = list(title = ""),
             showlegend = FALSE)
  })
  
  # Word Frequency
  output$word_freq_plot <- renderPlotly({
    corpus <- Corpus(VectorSource(df$Message))
    corpus <- tm_map(corpus, content_transformer(tolower))
    corpus <- tm_map(corpus, removePunctuation)
    corpus <- tm_map(corpus, removeNumbers)
    corpus <- tm_map(corpus, removeWords, stopwords("english"))
    
    dtm_freq <- DocumentTermMatrix(corpus)
    freq <- colSums(as.matrix(dtm_freq))
    freq <- sort(freq, decreasing = TRUE)
    top_words <- data.frame(word = names(freq[1:20]), freq = freq[1:20])
    
    plot_ly(top_words, x = ~freq, y = ~reorder(word, freq), type = 'bar',
            orientation = 'h', marker = list(color = '#4dabf7')) %>%
      layout(yaxis = list(title = ""),
             xaxis = list(title = "Fréquence"),
             margin = list(l = 100))
  })
  
  # Wordclouds
  output$wordcloud_spam <- renderPlot({
    spam_corpus <- Corpus(VectorSource(df$Message[df$Spam == 1]))
    spam_corpus <- tm_map(spam_corpus, content_transformer(tolower))
    spam_corpus <- tm_map(spam_corpus, removePunctuation)
    spam_corpus <- tm_map(spam_corpus, removeNumbers)
    spam_corpus <- tm_map(spam_corpus, removeWords, stopwords("english"))
    
    wordcloud(spam_corpus, max.words = 100,
              colors = brewer.pal(8, "Reds"),
              random.order = FALSE, scale = c(4, 0.5))
  })
  
  output$wordcloud_ham <- renderPlot({
    ham_corpus <- Corpus(VectorSource(df$Message[df$Spam == 0]))
    ham_corpus <- tm_map(ham_corpus, content_transformer(tolower))
    ham_corpus <- tm_map(ham_corpus, removePunctuation)
    ham_corpus <- tm_map(ham_corpus, removeNumbers)
    ham_corpus <- tm_map(ham_corpus, removeWords, stopwords("english"))
    
    wordcloud(ham_corpus, max.words = 100,
              colors = brewer.pal(8, "Greens"),
              random.order = FALSE, scale = c(4, 0.5))
  })
  
  # Data Table
  output$data_table <- renderDT({
    data <- df
    
    if (input$filter_category != "all") {
      data <- data[data$Category == input$filter_category, ]
    }
    
    datatable(
      data,
      options = list(
        pageLength = 10,
        scrollX = TRUE,
        language = list(url = '//cdn.datatables.net/plug-ins/1.10.11/i18n/French.json')
      ),
      filter = 'top'
    )
  })
}

# ============================================================
# Lancer l'application
# ============================================================

shinyApp(ui = ui, server = server)