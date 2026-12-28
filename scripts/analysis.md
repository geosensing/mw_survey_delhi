## Proportion of Men on the Streets

Run [the analysis](analysis.R) from the repository root with R and dplyr.

```sh
Rscript --vanilla scripts/analysis.R
```

The 1,958 photos span November 12, 2016 to January 11, 2017, from
10:09:03 to 19:00:04. Each received three ratings. The [task](../data/mturk_hit.png)
asked for integer counts of people on the street, excluding people in vehicles,
and of men among them. Of 5,874 ratings, two had nonnumeric answers, one
had a fractional count and 16 reported more men than people. We omit both
answers in each of these 19 ratings and average the remaining counts for
each photo. All photos retain at least two ratings.

| What gets equal weight? | Calculation | Share counted as men |
| --- | --- | ---: |
| Sightings | Sum the average counts of men across photos and divide by the sum of the average counts of people | 80.97% |
| Photos | Average the shares in 1,737 photos with people | 85.33% |
| Location IDs | Sum the photo counts within each ID, then average the shares for 195 IDs with people | 84.50% |

The 221 photos with zero estimated people contribute zero to the pooled
counts. They also enter the average number of people per photo at each
location. We omit them from the mean of photo shares because their shares
are undefined. The same applies to one of the 196 location IDs in the
mean of location shares. Four pairs of IDs share recorded coordinates.

Across the 195 nonempty location IDs, the correlation between people per
photo and the share counted as men was −0.225. Repeated sightings are
possible, and these photos cannot establish why the shares differ.
