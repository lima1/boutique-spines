library(openxlsx)
library(data.table)

# openxlsx does not decode XML escapes in inline-string cells (which openpyxl writes):
# "Sid &amp; Nancy", or text left with a leading 'xml:space="preserve">'. Undo that.
clean_text <- function(x) {
  for (n in names(x)) if (is.character(x[[n]])) {
    v <- sub('^xml:space="preserve">', "", x[[n]])
    v <- gsub("&lt;", "<", v, fixed = TRUE)
    v <- gsub("&gt;", ">", v, fixed = TRUE)
    v <- gsub("&quot;", '"', v, fixed = TRUE)
    v <- gsub("&apos;", "'", v, fixed = TRUE)
    x[[n]] <- gsub("&amp;", "&", v, fixed = TRUE)
  }
  x
}

# TMDB/IMDb values that did not come from Wikidata (named in Non-Wikidata IDs) and
# boxd.it codes must not be published (TMDB API terms, Letterboxd terms).
drop_non_wikidata <- function(x) {
  x$Letterboxd.ID <- NULL
  nw <- ifelse(is.na(x$`Non-Wikidata.IDs`), "", x$`Non-Wikidata.IDs`)
  x$TMDB.ID[grepl("TMDB", nw)] <- NA
  x$IMDb.ID[grepl("IMDb", nw)] <- NA
  x$`Non-Wikidata.IDs` <- NULL
  x
}

x <- read.xlsx("../data/radiance.xlsx", startRow=2)
x <- clean_text(x)
x$Own <- NULL
x$OOP <- NULL
x$UK.Release <-  openxlsx::convertToDate(x$UK.Release)
x$US.Release <-  openxlsx::convertToDate(x$US.Release)
x <- drop_non_wikidata(x)

fwrite(x, "../complete/radiance.csv", encoding = "UTF-8")

x <- read.xlsx("../data/ignite-films.xlsx", startRow=2)
x <- clean_text(x)
x$Own <- NULL
fwrite(x, "../complete/ignite-films.csv")
x <- read.xlsx("../data/subkultur-usa.xlsx", startRow=2)
x <- clean_text(x)
x$Own <- NULL
fwrite(x, "../complete/subkultur-usa.csv")

x <- read.xlsx("../data/criterion.xlsx", startRow=2)
x <- clean_text(x)
x$Own <- NULL
x$US.Release <-  openxlsx::convertToDate(x$US.Release)
x <- drop_non_wikidata(x)

fwrite(x, "../complete/criterion.csv", encoding = "UTF-8")
