library(readxl)
library(ggplot2)
library(dplyr)
library(hrbrthemes)

## First distribution for words
## Unknown = more than 10% of the raters in Muraki et al. (2023) indicated they did not know the expression

Ratings_concreteness_words <- read_excel("Ratings concreteness words.xlsx")
summary(Ratings_concreteness_words)

Ratings_concreteness_words$Known <- ifelse(Ratings_concreteness_words$Perc_known < .9,"Unknown","Known")

p <- Ratings_concreteness_words %>%
  ggplot( aes(x=GPT_Fam, fill=Known)) +
  geom_histogram( color="#e9ecef", alpha=0.6, position = 'identity') +
  scale_fill_manual(values=c("#69b3a2", "#404080")) +
  theme_ipsum() +
  labs(fill="")
p


## Then distribution for MWEs

Ratings_concreteness_MWE <- read_excel("Ratings concreteness MWE.xlsx")
summary(Ratings_concreteness_MWE)

Ratings_concreteness_MWE$Known <- ifelse(Ratings_concreteness_MWE$Perc_known < .9,"Unknown","Known")

p <- Ratings_concreteness_MWE %>%
  ggplot( aes(x=GPT_Fam, fill=Known)) +
  geom_histogram( color="#e9ecef", alpha=0.6, position = 'identity') +
  scale_fill_manual(values=c("#69b3a2", "#404080")) +
  theme_ipsum() +
  labs(fill="")
p

