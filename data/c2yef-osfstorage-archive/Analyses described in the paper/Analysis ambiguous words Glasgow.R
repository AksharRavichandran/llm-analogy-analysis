library(readxl)
Ambiguous_words_Glasgow <- read_excel("Ambiguous words Glasgow.xlsx")

## Make figure Glasgow familiarity ratings

fit1 <- lm(FAM ~ Ambiguous, data=Ambiguous_words_Glasgow)
summary(fit1)

library(visreg)
visreg(fit1)


## Make figure GPT4 estimates

fit1 <- lm(GPT_Fam ~ Ambiguous, data=Ambiguous_words_Glasgow)
summary(fit1)

library(visreg)
visreg(fit1)
