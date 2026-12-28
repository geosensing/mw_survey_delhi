library(dplyr)

mturk <- read.csv("data/batch_2808915_batch_results.csv")
print(range(mturk$Input.exif_date))
print(range(mturk$Input.exif_time))

# The HIT requested paired counts of up to three digits each.
ratings <- mturk |>
  mutate(
    men = suppressWarnings(as.numeric(Answer.total_men)),
    people = suppressWarnings(as.numeric(Answer.total_people))
  ) |>
  filter(
    is.finite(men), is.finite(people),
    men %% 1 == 0, people %% 1 == 0,
    men >= 0, men <= people, people <= 999
  )

photos <- ratings |>
  group_by(Input.id, Input.file_id) |>
  summarize(men = mean(men), people = mean(people), .groups = "drop")

# Include empty photos when measuring how busy a location was.
locations <- photos |>
  group_by(Input.id) |>
  summarize(
    people_per_photo = mean(people),
    men = sum(men),
    people = sum(people)
  )

nonempty <- filter(locations, people > 0)
estimates <- c(
  pooled = sum(photos$men) / sum(photos$people),
  photo = with(filter(photos, people > 0), mean(men / people)),
  location = with(nonempty, mean(men / people)),
  correlation = with(nonempty, cor(people_per_photo, men / people))
)
print(c(
  ratings = nrow(mturk), retained = nrow(ratings),
  photos = nrow(photos), empty_photos = sum(photos$people == 0),
  locations = nrow(locations), empty_locations = sum(locations$people == 0)
))
print(estimates)

# Reproduce the reported estimates for the archived batch.
stopifnot(
  nrow(mturk) == 5874, nrow(ratings) == 5855,
  nrow(photos) == 1958, n_distinct(mturk$Input.file_id) == nrow(photos),
  nrow(locations) == 196, sum(photos$people == 0) == 221, nrow(nonempty) == 195,
  all(photos$men <= photos$people),
  all(round(estimates, 6) == c(0.809746, 0.853327, 0.845032, -0.224632))
)
