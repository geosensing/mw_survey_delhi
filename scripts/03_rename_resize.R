# Run from the repository root on a fresh, flattened copy of the photos.
library(imager)

photos <- read.csv("data/photos_meta_exif.csv")
photos$file_id <- basename(photos$filename)
photos$unique_id <- 1000 + photos$no

# Check the whole mapping before renaming so unmatched files cannot
# overwrite one another as NA.jpg.
originals <- file.path("photos", photos$file_id)
names_out <- paste0(photos$unique_id, ".jpg")
renamed <- file.path("photos", names_out)
small <- file.path("small_photos", names_out)
stopifnot(
  !anyNA(photos$unique_id), !anyDuplicated(originals), !anyDuplicated(renamed),
  all(file.exists(originals)), !any(file.exists(renamed)),
  !any(file.exists(small))
)
if (!dir.exists("small_photos")) {
  stopifnot(dir.create("small_photos"))
}
stopifnot(all(file.rename(originals, renamed)))
write.csv(photos, "data/photos_meta_exif_new_id.csv", row.names = FALSE)

for (i in seq_along(renamed)) {
  photo <- load.image(renamed[i])
  save.image(resize(photo, -50, -50), small[i])
}
