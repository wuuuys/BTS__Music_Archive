
library(shiny)
library(tidyverse)
library(DT)

# 讀取 BTS 歌曲資料
bts <- read_csv("BTS_Mood_Songs.csv",
                show_col_types = FALSE)

# 建立推薦資料
recommend_data <- bts %>%
  select(track_name, album_name, Mood,
         popularity, danceability, energy,
         valence, tempo, acousticness,
         loudness, speechiness,
         instrumentalness, liveness) %>%
  drop_na() %>%
  arrange(desc(popularity)) %>%
  distinct(track_name, .keep_all = TRUE)

music_matrix <- recommend_data %>%
  select(danceability, energy, valence,
         tempo, acousticness, loudness,
         speechiness, instrumentalness,
         liveness) %>%
  scale()

# 歌曲推薦演算法
recommend_song <- function(song, n = 5) {
  index <- match(song, recommend_data$track_name)
  
  distance <- sqrt(rowSums(
    sweep(music_matrix, 2,
          music_matrix[index, ], "-")^2
  ))
  
  distance[index] <- Inf
  
  recommend_data %>%
    mutate(Distance = distance) %>%
    filter(is.finite(Distance)) %>%
    arrange(Distance) %>%
    slice_head(n = n) %>%
    select(track_name, album_name,
           Mood, popularity, Distance)
}

# 網站介面
ui <- navbarPage(
  
  title = "BTS Music Archive",
  
  header = tags$head(
    tags$style(HTML("
      body {
        background-color: #f5f0fc;
        color: #38254f;
        font-family: Arial, sans-serif;
      }
      .navbar-default {
        background-color: #38254f;
        border: none;
      }
      .navbar-default .navbar-brand,
      .navbar-default .navbar-nav > li > a {
        color: white !important;
      }
      .navbar-default .navbar-nav > .active > a {
        background-color: #9675cb !important;
      }
      .hero {
        background: linear-gradient(
          135deg, #38254f, #9675cb
        );
        color: white;
        padding: 55px 30px;
        border-radius: 18px;
        text-align: center;
        margin-bottom: 25px;
      }
      .stat-card {
        background: white;
        padding: 25px;
        border-radius: 15px;
        text-align: center;
        margin-bottom: 20px;
        box-shadow: 0 4px 12px #ded4ed;
      }
      .stat-card h2 {
        color: #9675cb;
        font-size: 36px;
      }
      .btn-primary {
        background-color: #9675cb;
        border-color: #9675cb;
      }
      .well {
        background-color: #eee5fa;
        border-radius: 15px;
      }
    "))
  ),
  
  # 首頁
  tabPanel(
    "Home",
    
    div(
      class = "hero",
      h4("방탄소년단 · BTS"),
      h1("BTS Music Archive"),
      h3("Find Your Purple Song"),
      p("A musical journey through BTS."),
      p("探索防彈少年團的音樂世界")
    ),
    
    fluidRow(
      column(3,
             div(class = "stat-card",
                 h2(nrow(bts)),
                 p("歌曲資料筆數"))
      ),
      column(3,
             div(class = "stat-card",
                 h2("9"),
                 p("音樂特徵"))
      ),
      column(3,
             div(class = "stat-card",
                 h2("5"),
                 p("分析圖表"))
      ),
      column(3,
             div(class = "stat-card",
                 h2("4"),
                 p("情緒類型"))
      )
    ),
    
    h3("About This Project"),
    p("本專題透過 R 語言分析 BTS 歌曲的音樂特徵，並利用歐氏距離建立相似歌曲推薦系統。")
  ),
  
  # 音樂分析
  tabPanel(
    "Music Analysis",
    
    h2("BTS Music Analysis"),
    
    selectInput(
      "analysis",
      "選擇分析圖表",
      choices = c(
        "熱門歌曲前十名" = "top10",
        "音樂特徵相關性熱圖" = "heatmap",
        "專輯音樂風格比較" = "album",
        "歌曲情緒分析" = "mood",
        "PCA 主成分分析" = "pca"
      )
    ),
    
    imageOutput("analysis_plot",
                height = "650px")
  ),
  
  # 歌曲資料庫
  tabPanel(
    "Song Database",
    
    h2("BTS Song Database"),
    p("搜尋歌曲、專輯及音樂特徵。"),
    
    DTOutput("song_table")
  ),
  
  # 歌曲推薦
  tabPanel(
    "Song Recommendation",
    
    h2("Find Your Purple Song"),
    p("選擇你喜歡的歌曲，探索相似的 BTS 音樂。"),
    
    sidebarLayout(
      
      sidebarPanel(
        
        selectizeInput(
          "song",
          "選擇歌曲",
          choices = sort(
            recommend_data$track_name
          ),
          selected = "Euphoria"
        ),
        
        sliderInput(
          "number",
          "推薦歌曲數量",
          min = 3,
          max = 10,
          value = 5
        ),
        
        actionButton(
          "recommend",
          "Recommend Songs",
          class = "btn-primary"
        )
      ),
      
      mainPanel(
        h3("Recommended Songs"),
        DTOutput("recommend_table")
      )
    )
  ),
  
  # 關於專題
  tabPanel(
    "About",
    
    h2("About This Project"),
    
    h3("研究目的"),
    p("分析 BTS 歌曲的音樂特徵及風格差異，建立互動式歌曲推薦系統。"),
    
    h3("研究方法"),
    tags$ul(
      tags$li("描述性統計分析"),
      tags$li("Pearson 相關性分析"),
      tags$li("PCA 主成分分析"),
      tags$li("歌曲情緒四象限分類"),
      tags$li("歐氏距離推薦演算法")
    ),
    
    h3("資料來源"),
    tags$a(
      href = "https://github.com/idoyell/spotify-audio-features-eda",
      "Spotify Audio Features Dataset",
      target = "_blank"
    ),
    
    h3("研究限制"),
    p("資料集未涵蓋所有 BTS 歌曲及發行年份，熱門程度也並非即時更新。推薦結果僅代表音樂特徵的相似性。"),
    
    h3("Development Tools"),
    p("R · RStudio · Shiny · GitHub"),
    
    hr(),
    p("Unofficial academic project for ARMY.")
  )
)

# 網站伺服器
server <- function(input, output, session) {
  
  # 顯示分析圖片
  output$analysis_plot <- renderImage({
    
    file <- switch(
      input$analysis,
      top10 = "BTS_Top10.png",
      heatmap = "BTS_Heatmap.png",
      album = "BTS_Album_Comparison.png",
      mood = "BTS_Mood_Analysis.png",
      pca = "BTS_PCA.png"
    )
    
    list(
      src = normalizePath(file),
      contentType = "image/png",
      style = paste(
        "width:100%;",
        "height:100%;",
        "object-fit:contain;"
      )
    )
    
  }, deleteFile = FALSE)
  
  # 歌曲資料庫
  output$song_table <- renderDT({
    
    bts %>%
      select(
        track_name, artists,
        album_name, popularity,
        Mood, danceability,
        energy, valence, tempo
      ) %>%
      datatable(
        filter = "top",
        options = list(
          pageLength = 10,
          scrollX = TRUE
        )
      )
  })
  
  # 推薦歌曲結果
  recommendation <- eventReactive(
    input$recommend,
    {
      recommend_song(
        input$song,
        input$number
      )
    },
    ignoreNULL = FALSE
  )
  
  output$recommend_table <- renderDT({
    
    recommendation() %>%
      mutate(Distance = round(Distance, 3)) %>%
      datatable(
        rownames = FALSE,
        options = list(
          dom = "t",
          scrollX = TRUE
        )
      )
  })
}

# 啟動網站
shinyApp(ui = ui, server = server)
