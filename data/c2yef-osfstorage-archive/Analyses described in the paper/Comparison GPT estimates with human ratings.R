
#### Merge the five datasets with FAM ratings

library(readxl)
Familiarity_MRC <- read_excel("Familiarity MRC.xlsx")
summary(Familiarity_MRC)
Familiarity_MRC$WORD <- tolower(Familiarity_MRC$WORD)
colnames(Familiarity_MRC) <- c("Words","MRC_Fam")

mydata <- Familiarity_MRC


Hoosier_familiarity <- read_excel("Hoosier familiarity.xlsx")
colnames(Hoosier_familiarity)[1] <- "Words"
colnames(Hoosier_familiarity)[5] <- "Hoosier_Fam"
Hoosier_familiarity <- Hoosier_familiarity[,c(1,5)]
summary(Hoosier_familiarity)

mydata <- merge(data.frame(mydata, row.names=NULL), data.frame(Hoosier_familiarity, row.names=NULL), 
                by = "Words", all = TRUE)


Bristol_norms <- read_excel("Bristol norms.xlsx")
summary(Bristol_norms)
Bristol_norms <- Bristol_norms[,c(1,5)]
colnames(Bristol_norms) <- c("Words","Bristol_Fam")
summary(Bristol_norms)

mydata <- merge(data.frame(mydata, row.names=NULL), data.frame(Bristol_norms, row.names=NULL), 
                by = "Words", all = TRUE)


Compound_ratings <- read_excel("Compound ratings.xlsx")
Compound_ratings <- Compound_ratings[,c(1,3)]
colnames(Compound_ratings) <- c("Words","Compound_Fam")
summary(Compound_ratings)

mydata <- merge(data.frame(mydata, row.names=NULL), data.frame(Compound_ratings, row.names=NULL), 
                by = "Words", all = TRUE)


Glasgow_norms <- read_excel("Glasgow norms.xlsx")
summary(Glasgow_norms)
Glasgow_norms <- Glasgow_norms[,c(1,8)]
colnames(Glasgow_norms)[2] <- "Glasgow_Fam"

mydata <- merge(data.frame(mydata, row.names=NULL), data.frame(Glasgow_norms, row.names=NULL), 
                by = "Words", all = TRUE)


# Calculate and show correlations
corplot1 <- cor(mydata[,2:6],use="pairwise.complete.obs")
corplot2 <- cor(mydata[,2:6],use="pairwise.complete.obs",method="spearman")

library(corrplot)
corrplot(corplot1, method = 'color',addCoef.col = "yellow",number.cex=0.75)
corrplot(corplot2, method = 'color',addCoef.col = "yellow",number.cex=0.75)

# How many observations are there in each cell?
crossprod(!is.na(mydata[,2:6]))


# Get GPT estimates
Full_list_GPT4_estimates_familiarity_and_Multilex_frequencies <- read_excel("Full list GPT4 estimates familiarity and Multilex frequencies.xlsx")
summary(Full_list_GPT4_estimates_familiarity_and_Multilex_frequencies)
Full_list_GPT4_estimates_familiarity_and_Multilex_frequencies <- 
  Full_list_GPT4_estimates_familiarity_and_Multilex_frequencies[,c(1,3)]
colnames(Full_list_GPT4_estimates_familiarity_and_Multilex_frequencies) <- c("Words","GPT_Fam")

mydata <- merge(data.frame(mydata, row.names=NULL), data.frame(Full_list_GPT4_estimates_familiarity_and_Multilex_frequencies, row.names=NULL), 
                by = "Words", all.x = TRUE, all.y=FALSE)

# Calculate and show correlations
corplot1 <- cor(mydata[,2:7],use="pairwise.complete.obs")
corplot2 <- cor(mydata[,2:7],use="pairwise.complete.obs",method="spearman")

library(corrplot)
corrplot(corplot1, method = 'color',addCoef.col = "yellow",number.cex=0.75)
corrplot(corplot2, method = 'color',addCoef.col = "yellow",number.cex=0.75)

# How many observations are there in each cell?
crossprod(!is.na(mydata[,2:7]))

# Calculate non-linear correlation as sqrt(R²) of model with restricted cubic splines and 4 knots

library(rms)
fit1 <- lm(GPT_Fam ~ rcs(MRC_Fam,4),data=mydata)
summary(fit1)
library(visreg)
visreg(fit1)

library(rms)
fit1 <- lm(GPT_Fam ~ rcs(Hoosier_Fam,4),data=mydata)
summary(fit1)
library(visreg)
visreg(fit1)

library(rms)
fit1 <- lm(GPT_Fam ~ rcs(Bristol_Fam,4),data=mydata)
summary(fit1)
library(visreg)
visreg(fit1)

library(rms)
fit1 <- lm(GPT_Fam ~ rcs(Compound_Fam,4),data=mydata)
summary(fit1)
library(visreg)
visreg(fit1)

library(rms)
fit1 <- lm(GPT_Fam ~ rcs(Glasgow_Fam,4),data=mydata)
summary(fit1)
library(visreg)
visreg(fit1)



### Analysis of the GPT estimates for the Glasgow norms

library(readxl)
Dataset_Scott_et_al <- read_excel("Dataset Scott et al.xlsx")
summary(Dataset_Scott_et_al)

mydata <- Dataset_Scott_et_al[,c(3:8)]
summary(mydata)

mydata <- na.omit(mydata)

corplot1 <- cor(mydata,use="complete.obs")
corplot2 <- cor(mydata,use="complete.obs",method="spearman")

crossprod(!is.na(mydata[,2:6]))

library(corrplot)
corrplot(corplot1, method = 'color',addCoef.col = "yellowgreen",number.cex=0.75)
corrplot(corplot2, method = 'color',addCoef.col = "yellowgreen",number.cex=0.75)

library(rms)
fit1 <- lm(FAM_GPT ~ rcs(FAM,3) + rcs(Multilex,3) + rcs(AoA,3) + 
             rcs(Prevalence,3),data=mydata)
summary(fit1)

library(visreg)
par(mfrow= c(2,2))
visreg(fit1)





### Analysis Hoosier database

library(readxl)
Hoosier_all_variables <- read_excel("Hoosier all variables.xlsx")
summary(Hoosier_all_variables)
Hoosier_all_variables$AoA <- as.numeric(Hoosier_all_variables$AoA)

mydata <- Hoosier_all_variables[,c(3,5:14)]
corplot1 <- cor(mydata,use="complete.obs")
corplot2 <- cor(mydata,use="complete.obs",method="spearman")

crossprod(!is.na(mydata))

library(corrplot)
par(mfrow= c(1,1))
corrplot(corplot1, method = 'color',addCoef.col = "black",number.cex=0.75)
corrplot(corplot2, method = 'color',addCoef.col = "black",number.cex=0.75)

library(EGAnet)
EGA(corplot2,n=1000)

colnames(mydata)
hist(mydata$prompt_logprob)
mydata$Hoosier_rank <- rank(mydata$prompt_logprob)
hist(mydata$Hoosier_rank)

mydata2 <- mydata[,c(1,2,8:12)]
mydata2 <- na.omit(mydata2)

fit1 <- lm(Hoosier_rank ~ poly(Familiarity_Nuss,2) + poly(Freq_Subtlex_US,2) 
           + poly(Prevalence,2) + poly(AoA,2),data=mydata2)
summary(fit1)

library(visreg)
par(mfrow= c(2,2))
visreg(fit1)

fit2 <- lm(Familiarity_Nuss ~ poly(Hoosier_rank,2) + poly(Freq_Subtlex_US,2) 
           + poly(Prevalence,2) + poly(AoA,2),data=mydata2)
summary(fit2)
par(mfrow= c(2,2))
visreg(fit2)

library(tidyr)
library(ggplot2)
xy <- data.frame(human_ratings = mydata$FAM,
                 GPT4_estimates = mydata$FAM_GPT_probs)
xy <- gather(xy)
ggplot(xy, aes(x = value, fill = key)) +
  geom_density(alpha = 0.2) +
  expand_limits(x = c(0, 0.3)) +
  labs(title="Density plots ratings", x="Rating") +
  theme(plot.title=element_text(size=25),
        axis.text=element_text(size=15),
        axis.title=element_text(size=18))




### Analysis data compound words Juhasz

library(readxl)
Data_Juhasz_2016 <- read_excel("Data Juhasz 2016.xlsx")
summary(Data_Juhasz_2016)
mydata <- Data_Juhasz_2016[,c(3:4)]

corplot1 <- cor(mydata,use="complete.obs")
corplot2 <- cor(mydata,use="complete.obs",method="spearman")

crossprod(!is.na(mydata))

library(corrplot)
par(mfrow= c(1,1))
corrplot(corplot1, method = 'color',addCoef.col = "black",number.cex=0.75)
corrplot(corplot2, method = 'color',addCoef.col = "black",number.cex=0.75)

colnames(mydata)
hist(mydata$GPT_FAM)

library(rms)
fit1 <- lm(GPT_FAM ~ rcs(FAM,3),data=mydata)
summary(fit1)

library(visreg)
par(mfrow= c(1,1))
visreg(fit1)

library(tidyr)
library(ggplot2)
xy <- data.frame(human_ratings = mydata$FAM,
                 GPT4_estimates = mydata$GPT_FAM)
xy <- gather(xy)
ggplot(xy, aes(x = value, fill = key)) +
  geom_density(alpha = 0.2) +
  expand_limits(x = c(0, 0.3)) +
  labs(title="Density plots ratings", x="Rating") +
  theme(plot.title=element_text(size=25),
        axis.text=element_text(size=15),
        axis.title=element_text(size=18))


