
library(sf)
library(tmap) 
library(tmaptools)
library(RSQLite)
library(tidyverse)
library(readr)

shape <- st_read(
  "C:/Users/sunny/OneDrive - University College London/GIS/week1/statistical-gis-boundaries-london/ESRI/London_Borough_Excluding_MHW.shp")

mycsv <- read_csv(
  "C:/Users/sunny/OneDrive - University College London/GIS/week1/fly-tipping-borough.csv",
  locale = locale(encoding = "GB18030"),
  show_col_types = FALSE
)

# 更安全：把列名先改掉（可选）
#mycsv <- mycsv %>% rename(`2012_13` = `2012-13`)

# 用 left_join 保留 sf
shape <- shape %>%
  left_join(mycsv, by = c("GSS_CODE" = "Row_Labels"))

tmap_mode("plot")

# 如果没改列名，用反引号
qtm(shape, fill = "2012-13")

# write to a .gpkg
shape %>%
  st_write(.,"C:/Users/sunny/OneDrive - University College London/GIS/week1/R wk1.gpkg",
           "london_boroughs_fly_tipping",
           delete_layer=TRUE)
# connect to the .gpkg
con <- dbConnect(SQLite(),dbname="C:/Users/sunny/OneDrive - University College London/GIS/week1/R wk1.gpkg")
# list what is in it
con %>%
  dbListTables()
# add the original .csv
con %>%
  dbWriteTable(.,
               "original_csv",
               mycsv,
               overwrite=TRUE)
# disconnect from it
con %>% 
  dbDisconnect()
library(usethis)
use_git()

