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

# TMDB/IMDb values and Letterboxd slugs that did not come from Wikidata (named in Non-Wikidata IDs) and
# boxd.it codes must not be published (TMDB API terms, Letterboxd terms).
drop_non_wikidata <- function(x) {
  if (!"Non-Wikidata.IDs" %in% names(x)) return(x)  # sheet without ID columns
  x$Letterboxd.ID <- NULL
  nw <- ifelse(is.na(x$`Non-Wikidata.IDs`), "", x$`Non-Wikidata.IDs`)
  x$TMDB.ID[grepl("TMDB", nw)] <- NA
  x$IMDb.ID[grepl("IMDb", nw)] <- NA
  x$Letterboxd.slug[grepl("Letterboxd", nw)] <- NA  # slugs Wikidata doesn't have (from a Letterboxd list)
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

x <- read.xlsx("../data/criterion.xlsx", startRow=2)
x <- clean_text(x)
x$Own <- NULL
x$US.Release <-  openxlsx::convertToDate(x$US.Release)
x <- drop_non_wikidata(x)

fwrite(x, "../complete/criterion.csv", encoding = "UTF-8")

# Vinegar Syndrome: one file per label (partner labels, and from 2027 VS's own labels), without Own and Label.
# A label whose lowest spine number is 1 (AGFA-001, KANI-001 ...) goes to complete/, the others (only part of the
# label's catalogue is sold by VS, e.g. Delirium Home Video) to incomplete/. Subkultur USA comes from here too
# (data/subkultur-usa.xlsx is no longer exported).
label_file <- function(x) {
  x <- tolower(gsub("&", " and ", x, fixed = TRUE))
  x <- gsub("['’]", "", x)
  gsub("^-|-$", "", gsub("[^a-z0-9]+", "-", x))
}
dir.create("../incomplete", showWarnings = FALSE)
for (name in c("vinegar_partners", "vinegar")) {
  f <- paste0("../data/", name, ".xlsx")
  if (!file.exists(f)) next
  x <- read.xlsx(f, startRow=2)
  x <- clean_text(x)
  x$Own <- NULL
  x$US.Release <-  openxlsx::convertToDate(x$US.Release)
  x <- drop_non_wikidata(x)
  for (label in unique(x$Label)) {
    out <- label_file(label)
    y <- x[x$Label == label, ]
    y$Label <- NULL
    nums <- suppressWarnings(as.integer(sub("^.*?(\\d+)\\D*$", "\\1", y$Spine)))
    dest <- if (isTRUE(min(nums, na.rm = TRUE) == 1)) "complete" else "incomplete"
    other <- if (dest == "complete") "incomplete" else "complete"
    unlink(paste0("../", other, "/", out, ".csv"))  # label moved between folders
    fwrite(y, paste0("../", dest, "/", out, ".csv"), encoding = "UTF-8")
  }
}
