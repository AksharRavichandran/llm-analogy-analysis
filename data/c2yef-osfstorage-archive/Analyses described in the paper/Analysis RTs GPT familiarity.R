## Analysis data English Lexicon Project

library(readxl)
elexicon_analysis <- read_excel("elexicon analysis.xlsx")
summary(elexicon_analysis)

mydata <- elexicon_analysis[,c(2:12)]
mydata$I_Mean_RT <- as.numeric(mydata$I_Mean_RT)
mydata$I_Zscore <- as.numeric(mydata$I_Zscore)
mydata$I_NMG_Mean_RT <- as.numeric(mydata$I_NMG_Mean_RT)
summary(mydata)

# correlations 
corplot1 <- cor(mydata,use="pairwise.complete.obs")
corplot2 <- cor(mydata,use="pairwise.complete.obs",method="spearman")

library(corrplot)
par(mfrow= c(1,1))
corrplot(corplot1, method = 'color',addCoef.col = "yellowgreen",number.cex=0.75)
corrplot(corplot2, method = 'color',addCoef.col = "yellowgreen",number.cex=0.75)

# How many observations are there in each cell?
crossprod(!is.na(mydata[,2:11]))

# How much variance is accounted for?

library(rms)
library(visreg)
fit1 <- lm(I_Mean_Accuracy ~ rcs(SUBTLEX,4),data=mydata)
summary(fit1)
visreg(fit1)

fit1 <- lm(I_Mean_Accuracy ~ rcs(MultiLex,4),data=mydata)
summary(fit1)
visreg(fit1)

fit1 <- lm(I_Mean_Accuracy ~ rcs(UCD_SD,4),data=mydata)
summary(fit1)
visreg(fit1)

fit1 <- lm(I_Mean_Accuracy ~ rcs(GPT,4),data=mydata)
summary(fit1)
visreg(fit1)


# For RT analysis, only RTs for words that had > 85% chance of being recognized
mydata2 <- subset(mydata,I_Mean_Accuracy > 0.85)

fit1 <- lm(I_Zscore ~ rcs(SUBTLEX,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(I_Zscore ~ rcs(MultiLex,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(I_Zscore ~ rcs(UCD_SD,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(I_Zscore ~ rcs(GPT,4),data=mydata2)
summary(fit1)
visreg(fit1)

# Control for length

fit1 <- lm(I_Zscore ~ rcs(SUBTLEX,4) + rcs(Length,4),data=mydata2)
summary(fit1)
par(mfrow= c(1,2))
visreg(fit1)

fit1 <- lm(I_Zscore ~ rcs(MultiLex,4) + rcs(Length,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(I_Zscore ~ rcs(UCD_SD,4) + rcs(Length,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(I_Zscore ~ rcs(GPT,4) + rcs(Length,4),data=mydata2)
summary(fit1)
visreg(fit1)


## naming

fit1 <- lm(I_NMG_Mean_Accuracy ~ rcs(SUBTLEX,4),data=mydata)
summary(fit1)
visreg(fit1)

fit1 <- lm(I_NMG_Mean_Accuracy ~ rcs(MultiLex,4),data=mydata)
summary(fit1)
visreg(fit1)

fit1 <- lm(I_NMG_Mean_Accuracy ~ rcs(UCD_SD,4),data=mydata)
summary(fit1)
visreg(fit1)

fit1 <- lm(I_Mean_Accuracy ~ rcs(GPT,4),data=mydata)
summary(fit1)
visreg(fit1)


# For RT analysis, only RTs for words that had > 85% chance of being recognized
mydata2 <- subset(mydata,I_NMG_Mean_Accuracy > 0.85)

fit1 <- lm(I_NMG_Zscore ~ rcs(SUBTLEX,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(I_NMG_Zscore ~ rcs(MultiLex,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(I_NMG_Zscore ~ rcs(UCD_SD,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(I_NMG_Zscore ~ rcs(GPT,4),data=mydata2)
summary(fit1)
visreg(fit1)

# control for length
fit1 <- lm(I_NMG_Zscore ~ rcs(SUBTLEX,4) + rcs(Length,4),data=mydata2)
summary(fit1)
par(mfrow= c(1,2))
visreg(fit1)

fit1 <- lm(I_NMG_Zscore ~ rcs(MultiLex,4) + rcs(Length,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(I_NMG_Zscore ~ rcs(UCD_SD,4) + rcs(Length,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(I_NMG_Zscore ~ rcs(GPT,4) + rcs(Length,4),data=mydata2)
summary(fit1)
visreg(fit1)






#### Analysis BLP

library(readxl)
BLPdata_words <- read_excel("BLPdata_words.xlsx")
summary(BLPdata_words)

mydata <- BLPdata_words[,c(4:11)]
summary(mydata)

corplot1 <- cor(mydata,use="pairwise.complete.obs")
corplot2 <- cor(mydata,use="pairwise.complete.obs",method="spearman")

library(corrplot)
corrplot(corplot1, method = 'color',addCoef.col = "yellowgreen",number.cex=0.75)
corrplot(corplot2, method = 'color',addCoef.col = "yellowgreen",number.cex=0.75)

library(rms)
library(visreg)

fit1 <- lm(acc_BLP ~ rcs(SUBTLEX,4),data=mydata)
summary(fit1)
par(mfrow= c(1,1))
visreg(fit1)

fit1 <- lm(acc_BLP ~ rcs(Multilex,4),data=mydata)
summary(fit1)
visreg(fit1)

fit1 <- lm(acc_BLP ~ rcs(UCD_SD,4),data=mydata)
summary(fit1)
visreg(fit1)

fit1 <- lm(acc_BLP ~ rcs(GPT,4),data=mydata)
summary(fit1)
visreg(fit1)

# for RT only > 85% correct
mydata2 <- subset(mydata,acc_BLP > .85)

fit1 <- lm(RT_BLP ~ rcs(SUBTLEX,4),data=mydata2)
summary(fit1)
par(mfrow= c(1,1))
visreg(fit1)

fit1 <- lm(RT_BLP ~ rcs(Multilex,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(RT_BLP ~ rcs(GPT,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(RT_BLP ~ rcs(UCD_SD,4),data=mydata2)
summary(fit1)
visreg(fit1)

# control for length
fit1 <- lm(RT_BLP ~ rcs(SUBTLEX,4) + rcs(nletters,4),data=mydata2)
summary(fit1)
par(mfrow= c(1,2))
visreg(fit1)

fit1 <- lm(RT_BLP ~ rcs(Multilex,4) + rcs(nletters,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(RT_BLP ~ rcs(GPT,4) + rcs(nletters,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(RT_BLP ~ rcs(UCD_SD,4) + rcs(nletters,4),data=mydata2)
summary(fit1)
visreg(fit1)


# look at z scores
fit1 <- lm(zrt_BLP ~ rcs(SUBTLEX,4),data=mydata)
summary(fit1)
par(mfrow= c(1,1))
visreg(fit1)

fit1 <- lm(zrt_BLP ~ rcs(Multilex,4),data=mydata)
summary(fit1)
visreg(fit1)

fit1 <- lm(zrt_BLP ~ rcs(GPT,4),data=mydata)
summary(fit1)
visreg(fit1)

fit1 <- lm(zrt_BLP ~ rcs(UCD_SD,4),data=mydata)
summary(fit1)
visreg(fit1)




### ECP data

library(readxl)
English_Crowdsourcing_Project_All_Native_Speakers <- read_excel("English Crowdsourcing Project All Native Speakers.xlsx")
summary(English_Crowdsourcing_Project_All_Native_Speakers)

mydata <- English_Crowdsourcing_Project_All_Native_Speakers[,c(2:11)]
colnames(mydata)

corplot1 <- cor(mydata,use="complete.obs")
corplot2 <- cor(mydata,use="complete.obs",method="spearman")

library(corrplot)
corrplot(corplot1, method = 'color',addCoef.col = "yellowgreen",number.cex=0.75)
corrplot(corplot2, method = 'color',addCoef.col = "yellowgreen",number.cex=0.75)

library(rms)
fit1 <- lm(accuracy ~ rcs(SUBTLEX,4),data=mydata)
summary(fit1)
library(visreg)
par(mfrow= c(1,2))
visreg(fit1)

fit1 <- lm(accuracy ~ rcs(Multilex,4),data=mydata)
summary(fit1)
visreg(fit1)

fit1 <- lm(accuracy ~ rcs(UCD_SD,4),data=mydata)
summary(fit1)
visreg(fit1)

fit1 <- lm(accuracy ~ rcs(GPT,4),data=mydata)
summary(fit1)
visreg(fit1)


# for RT only > 85% correct
mydata2 <- subset(mydata,accuracy > .85)

fit1 <- lm(rt_correct_mean ~ rcs(SUBTLEX,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(rt_correct_mean ~ rcs(Multilex,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(rt_correct_mean ~ rcs(UCD_SD,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(rt_correct_mean ~ rcs(GPT,4),data=mydata2)
summary(fit1)
visreg(fit1)

# Control for length
fit1 <- lm(rt_correct_mean ~ rcs(SUBTLEX,4) + rcs(Length,4),data=mydata2)
summary(fit1)
par(mfrow= c(1,2))
visreg(fit1)

fit1 <- lm(rt_correct_mean ~ rcs(Multilex,4) + rcs(Length,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(rt_correct_mean ~ rcs(UCD_SD,4) + rcs(Length,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(rt_correct_mean ~ rcs(GPT,4) + rcs(Length,4),data=mydata2)
summary(fit1)
visreg(fit1)




## AELP analysis


library(readxl)
AELP_data <- read_excel("AELP data.xlsx")
summary(AELP_data)

mydata <- AELP_data[,c(2:16)]
summary(mydata)

corplot1 <- cor(mydata,use="complete.obs")
corplot2 <- cor(mydata,use="complete.obs",method="spearman")

library(corrplot)
corrplot(corplot1, method = 'color',addCoef.col = "yellowgreen",number.cex=0.75)
corrplot(corplot2, method = 'color',addCoef.col = "yellowgreen",number.cex=0.75)

library(rms)
library(visreg)
mydata$acc <- (mydata$sg_ldt_acc+mydata$us_ldt_acc+mydata$uk_ldt_acc)/3
mydata$RT <- (mydata$sg_ldt_rt_m + mydata$us_ldt_rt_m + mydata$uk_ldt_rt_m)/3

fit1 <- lm(acc ~ rcs(SUBTLEX_US,4),data=mydata)
summary(fit1)
par(mfrow= c(1,1))
visreg(fit1)

fit1 <- lm(acc ~ rcs(Multilex,4),data=mydata)
summary(fit1)
visreg(fit1)

fit1 <- lm(acc ~ rcs(UCD_SD,4),data=mydata)
summary(fit1)
visreg(fit1)

fit1 <- lm(acc ~ rcs(GPT,4),data=mydata)
summary(fit1)
visreg(fit1)

# only words that are recognized
mydata2 <- subset(mydata,acc > .85)

fit1 <- lm(RT ~ rcs(SUBTLEX_US,4),data=mydata2)
summary(fit1)
par(mfrow= c(1,1))
visreg(fit1)

fit1 <- lm(RT ~ rcs(Multilex,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(RT ~ rcs(UCD_SD,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(RT ~ rcs(GPT,4),data=mydata2)
summary(fit1)
visreg(fit1)

# Correct for length

fit1 <- lm(RT ~ rcs(SUBTLEX_US,4) + rcs(n_phon,4),data=mydata2)
summary(fit1)
par(mfrow= c(1,2))
visreg(fit1)

fit1 <- lm(RT ~ rcs(Multilex,4) + rcs(n_phon,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(RT ~ rcs(UCD_SD,4) + rcs(n_phon,4),data=mydata2)
summary(fit1)
visreg(fit1)

fit1 <- lm(RT ~ rcs(GPT,4) + rcs(n_phon,4),data=mydata2)
summary(fit1)
visreg(fit1)





fit1 <- lm(us_ldt_acc ~ rcs(SUBTLEX_US,4),data=mydata)
summary(fit1)
par(mfrow= c(1,1))
visreg(fit1)

fit1 <- lm(us_ldt_acc ~ rcs(Multilex,4),data=mydata)
summary(fit1)
visreg(fit1)

fit1 <- lm(us_ldt_acc ~ rcs(GPT,4),data=mydata)
summary(fit1)
visreg(fit1)

fit1 <- lm(us_ldt_acc ~ rcs(UCD_SD,4),data=mydata)
summary(fit1)
visreg(fit1)

fit1 <- lm(us_ldt_rt_m ~ rcs(SUBTLEX_US,4),data=mydata)
summary(fit1)
par(mfrow= c(1,1))
visreg(fit1)

fit1 <- lm(us_ldt_rt_m ~ rcs(Multilex,4),data=mydata)
summary(fit1)
visreg(fit1)

fit1 <- lm(us_ldt_rt_m ~ rcs(GPT,4),data=mydata)
summary(fit1)
visreg(fit1)

fit1 <- lm(us_ldt_rt_m ~ rcs(UCD_SD,4),data=mydata)
summary(fit1)
visreg(fit1)





## Analysis family size

library(readxl)
Word_families <- read_excel("Word_families.XLSX",col_types = c("text", "numeric", "text", 
                "numeric", "numeric", "numeric","numeric"))
summary(Word_families)
Word_families$fam_size <- log10(Word_families$fam_size)
mydata <- na.omit(Word_families[,4:7])

fit1 <- lm(GPT_Fam ~ rcs(fam_size,4) + rcs(Multilex,4), data=mydata)
summary(fit1)
visreg(fit1)

fit1 <- lm(GPT_Fam ~ fam_size*Multilex, data=mydata)
summary(fit1)
visreg(fit1)

library(mgcv)
mod_gam = gam(GPT_Fam ~ te(fam_size, Multilex), data = mydata)
summary(mod_gam)

par(mfrow= c(1,2))

mydata$invRT <- 6000/mydata$RT_ECP
mod_gam2 = gam(invRT ~ te(fam_size, Multilex), data = mydata)
summary(mod_gam)

vis.gam(
  mod_gam2,
  type      = 'response',
  plot.type = 'contour',
  phi       = 30,
  theta     = 30,
  n.grid    = 500,
  border    = NA
)

vis.gam(
  mod_gam,
  type      = 'response',
  plot.type = 'contour',
  phi       = 30,
  theta     = 30,
  n.grid    = 500,
  border    = NA
)



