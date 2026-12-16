library(openxlsx)
library(data.table)

x <- read.xlsx("../data/radiance.xlsx", startRow=2)
x$Own <- NULL
x$OOP <- NULL
x$UK.Release <-  openxlsx::convertToDate(x$UK.Release)
x$US.Release <-  openxlsx::convertToDate(x$US.Release)

fwrite(x, "../complete/radiance.csv", encoding = "UTF-8")

x <- read.xlsx("../data/ignite-films.xlsx", startRow=2)
x$Own <- NULL
fwrite(x, "../complete/ignite-films.csv")
x <- read.xlsx("../data/subkultur-usa.xlsx", startRow=2)
x$Own <- NULL
fwrite(x, "../complete/subkultur-usa.csv")

x <- read.xlsx("../data/criterion.xlsx", startRow=2)
x$Own <- NULL
x$US.Release <-  openxlsx::convertToDate(x$US.Release)

fwrite(x, "../complete/criterion.csv", encoding = "UTF-8")
