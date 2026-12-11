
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

# 9. BTS 熱門歌曲前十名
top10 <- bts %>%
  arrange(desc(popularity)) %>%
  distinct(track_name, .keep_all = TRUE) %>%
  slice_head(n = 10)

p1 <- ggplot(top10, 
             aes(x = reorder(track_name, popularity),
                 y = popularity)) +
  geom_col(fill = "#9370DB", width = 0.7) +
  geom_text(aes(label = popularity), hjust = -0.2) +
  coord_flip() +
  scale_y_continuous(limits = c(0, 110)) +
  labs(
    title = "BTS Top 10 Popular Songs",
    subtitle = "Based on Spotify Dataset",
    x = "Song",
    y = "Popularity"
  ) +
  theme_minimal(base_size = 14)

print(p1)

# 儲存圖片
ggsave("BTS_Top10.png", p1,
       width = 10, height = 6, dpi = 300)

# 10. 音樂特徵相關性分析
features <- bts %>%
  select(danceability, energy, valence,
         tempo, acousticness, loudness,
         speechiness, instrumentalness,
         liveness, popularity)

# 計算相關係數
cor_matrix <- cor(features, use = "complete.obs")

# 繪製相關性熱圖
pheatmap(
  cor_matrix,
  color = colorRampPalette(
    c("#54278F", "#FFFFFF", "#E78AC3")
  )(100),
  display_numbers = TRUE,
  number_format = "%.2f",
  cluster_rows = FALSE,
  cluster_cols = FALSE,
  main = "BTS Audio Features Correlation",
  fontsize = 10,
  breaks = seq(-1, 1, length.out = 101)
)

# 儲存熱圖
pheatmap(
  cor_matrix,
  color = colorRampPalette(
    c("#54278F", "#FFFFFF", "#E78AC3")
  )(100),
  display_numbers = TRUE,
  number_format = "%.2f",
  cluster_rows = FALSE,
  cluster_cols = FALSE,
  main = "BTS Audio Features Correlation",
  breaks = seq(-1, 1, length.out = 101),
  filename = "BTS_Heatmap.png",
  width = 10,
  height = 8
)

# 11. 不同專輯音樂風格比較
album_features <- bts %>%
  group_by(album_name) %>%
  summarise(
    songs = n(),
    Danceability = mean(danceability, na.rm = TRUE),
    Energy = mean(energy, na.rm = TRUE),
    Valence = mean(valence, na.rm = TRUE),
    Acousticness = mean(acousticness, na.rm = TRUE)
  ) %>%
  filter(songs >= 5) %>%
  pivot_longer(
    cols = c(Danceability, Energy,
             Valence, Acousticness),
    names_to = "Feature",
    values_to = "Score"
  )

# 繪製專輯比較圖
p3 <- ggplot(album_features,
             aes(x = album_name,
                 y = Score,
                 fill = Feature)) +
  geom_col(position = "dodge") +
  scale_fill_manual(values = c(
    "Danceability" = "#9675CB",
    "Energy" = "#6247AA",
    "Valence" = "#E78AC3",
    "Acousticness" = "#B8A9E0"
  )) +
  coord_flip() +
  labs(
    title = "BTS Album Music Style Comparison",
    x = "Album",
    y = "Average Score",
    fill = "Audio Feature"
  ) +
  theme_minimal(base_size = 12)

print(p3)

# 儲存圖片
ggsave("BTS_Album_Comparison.png",
       p3, width = 12, height = 8, dpi = 300)

# 12. BTS 歌曲情緒分類
bts_mood <- bts %>%
  mutate(
    Mood = case_when(
      energy >= 0.5 & valence >= 0.5 ~ "Happy",
      energy >= 0.5 & valence < 0.5 ~ "Intense",
      energy < 0.5 & valence >= 0.5 ~ "Relaxed",
      energy < 0.5 & valence < 0.5 ~ "Melancholic",
      TRUE ~ NA_character_
    )
  )

# 繪製歌曲情緒散布圖
p4 <- ggplot(bts_mood,
             aes(x = valence,
                 y = energy,
                 color = Mood)) +
  geom_point(size = 3, alpha = 0.7) +
  geom_vline(xintercept = 0.5,
             linetype = "dashed") +
  geom_hline(yintercept = 0.5,
             linetype = "dashed") +
  scale_color_manual(values = c(
    "Happy" = "#E78AC3",
    "Intense" = "#6247AA",
    "Relaxed" = "#B8A9E0",
    "Melancholic" = "#8496CC"
  )) +
  coord_cartesian(xlim = c(0, 1),
                  ylim = c(0, 1)) +
  labs(
    title = "BTS Song Mood Analysis",
    x = "Valence",
    y = "Energy",
    color = "Mood"
  ) +
  theme_minimal(base_size = 14)

print(p4)

# 儲存圖片
ggsave("BTS_Mood_Analysis.png",
       p4, width = 10, height = 8, dpi = 300)

# 查看各情緒類型的歌曲數量
table(bts_mood$Mood)

# 儲存歌曲情緒分類資料
write_csv(bts_mood, "BTS_Mood_Songs.csv")

# 13. PCA 主成分分析
pca_data <- bts_mood %>%
  select(track_name, Mood,
         danceability, energy, valence,
         tempo, acousticness, loudness,
         speechiness, instrumentalness,
         liveness) %>%
  drop_na()

# 選取音樂特徵
pca_features <- pca_data %>%
  select(-track_name, -Mood)

# 執行標準化 PCA
pca_result <- prcomp(
  pca_features,
  center = TRUE,
  scale. = TRUE
)

# 整理 PCA 結果
pca_scores <- as.data.frame(pca_result$x)
pca_scores$Song <- pca_data$track_name
pca_scores$Mood <- pca_data$Mood

# 計算解釋變異比例
variance <- summary(pca_result)$importance[2, ] * 100

# 繪製 PCA 散布圖
p5 <- ggplot(pca_scores,
             aes(x = PC1, y = PC2,
                 color = Mood)) +
  geom_point(size = 3, alpha = 0.7) +
  scale_color_manual(values = c(
    "Happy" = "#E78AC3",
    "Intense" = "#6247AA",
    "Relaxed" = "#B8A9E0",
    "Melancholic" = "#8496CC"
  )) +
  labs(
    title = "BTS Music Style PCA",
    x = paste0("PC1 (", round(variance[1], 1), "%)"),
    y = paste0("PC2 (", round(variance[2], 1), "%)"),
    color = "Mood"
  ) +
  theme_minimal(base_size = 14)

print(p5)

# 儲存圖片
ggsave("BTS_PCA.png", p5,
       width = 10, height = 8, dpi = 300)

# 查看 PCA 分析結果
summary(pca_result)

# 14. 建立歌曲推薦資料
recommend_data <- bts_mood %>%
  select(track_name, album_name, Mood,
         popularity, danceability, energy,
         valence, tempo, acousticness,
         loudness, speechiness,
         instrumentalness, liveness) %>%
  drop_na() %>%
  arrange(desc(popularity)) %>%
  distinct(track_name, .keep_all = TRUE)

# 音樂特徵標準化
music_matrix <- recommend_data %>%
  select(danceability, energy, valence,
         tempo, acousticness, loudness,
         speechiness, instrumentalness,
         liveness) %>%
  scale()

# 建立歌曲推薦函數
recommend_song <- function(song, n = 5) {
  
  index <- match(song, recommend_data$track_name)
  
  if (is.na(index)) {
    stop("Song not found.")
  }
  
  distance <- sqrt(rowSums(
    sweep(music_matrix, 2,
          music_matrix[index, ], "-")^2
  ))
  
  distance[index] <- Inf
  
  result <- recommend_data %>%
    mutate(Distance = distance) %>%
    filter(is.finite(Distance)) %>%
    arrange(Distance) %>%
    slice_head(n = n) %>%
    select(track_name, album_name,
           Mood, popularity, Distance)
  
  return(result)
}

# 測試歌曲推薦功能
recommend_song("Euphoria", 5)
