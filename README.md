
# BTS Music Archive

### Find Your Purple Song

基於 R 語言與 Shiny 的 BTS 音樂風格分析與歌曲推薦系統。

## 研究動機

透過資料分析探索 BTS 歌曲的音樂特徵、
專輯風格及歌曲之間的相似性，
並建立具有互動功能的歌曲推薦網站。

## 資料來源

[Spotify Audio Features Dataset](https://github.com/idoyell/spotify-audio-features-eda)

- 原始資料：114,000 筆
- BTS 歌曲樣本：165 筆
- 原始資料欄位：21 個
- 推薦演算法使用：9 項音樂特徵

## 研究方法

- 資料清理與篩選
- 描述性統計分析
- Pearson 相關性分析
- PCA 主成分分析
- 歌曲情緒四象限分類
- 歐氏距離歌曲推薦演算法

## 分析結果

### 1. 熱門歌曲前十名

![Top 10](BTS_Top10.png)

### 2. 音樂特徵相關性熱圖

![Heatmap](BTS_Heatmap.png)

### 3. 專輯音樂風格比較

![Album Comparison](BTS_Album_Comparison.png)

### 4. 歌曲情緒分析

![Mood Analysis](BTS_Mood_Analysis.png)

| 情緒類型 | 樣本數 |
|---|---:|
| Happy | 82 |
| Intense | 70 |
| Melancholic | 10 |
| Relaxed | 3 |

### 5. PCA 主成分分析

![PCA](BTS_PCA.png)

- PC1：31.1%
- PC2：18.5%
- 累積解釋變異比例：49.6%

## 歌曲推薦系統

使用九項標準化音樂特徵，
透過歐氏距離計算歌曲相似性。

以 Euphoria 為例，推薦結果如下：

1. Trivia 轉 : Seesaw
2. Answer : Love Myself
3. Trivia 承 : Love
4. Crystal Snow
5. Like

## Shiny 網站功能

- Home：專題首頁
- Music Analysis：音樂分析圖表
- Song Database：歌曲資料搜尋
- Song Recommendation：相似歌曲推薦
- About：研究方法與資料來源

## 使用工具

- R
- RStudio
- Shiny
- GitHub
- tidyverse
- ggplot2
- pheatmap
- plotly
- DT

## 執行方式

1. 下載本 GitHub 專案。
2. 從資料來源下載 dataset.csv。
3. 將 CSV 放入專案資料夾。
4. 開啟 RStudio，將工作目錄設為專案資料夾。
5. 安裝所需套件：

```r
install.packages(c(
  "tidyverse",
  "pheatmap",
  "plotly",
  "shiny",
  "DT"
))
```

6. 執行分析程式：

```r
source("BTS_analysis.R")
```

7. 確認 BTS_Mood_Songs.csv 已產生。
8. 啟動 Shiny 網站：

```r
shiny::runApp(".")
```

## 研究限制

- 資料集未涵蓋所有 BTS 歌曲。
- 部分資料包含合作歌曲及不同發行版本。
- 熱門程度並非即時 Spotify 排名。
- 情緒分類不代表歌曲歌詞的實際含義。
- 推薦結果僅反映音樂特徵的相似性。
- 原始 CSV 未隨專案上傳。

---

Unofficial academic project for ARMY.

BTS Music Archive | R Programming Final Project
