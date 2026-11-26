
# ==========================================
# BTS Music Archive
# BTS 音樂風格分析與歌曲推薦系統
# ==========================================

# 1. 載入套件
library(tidyverse)
library(pheatmap)
library(plotly)
library(shiny)
library(DT)

# 2. 匯入 Spotify 歌曲資料集
spotify <- read_csv("dataset.csv")

# 3. 查看資料筆數及欄位
dim(spotify)
colnames(spotify)

# 4. 查看 Spotify 資料表
View(spotify)

# 5. 篩選 BTS 歌曲（包含合作歌曲）
bts <- spotify %>%
  filter(str_detect(artists, "(^|;)\\s*BTS\\s*(;|$)")) %>%
  distinct(track_id, .keep_all = TRUE)

# 6. 查看 BTS 歌曲數量
nrow(bts)

# 7. 查看 BTS 歌曲資料表
View(bts)

# 8. 儲存 BTS 專屬資料集
write_csv(bts, "BTS_songs.csv")
