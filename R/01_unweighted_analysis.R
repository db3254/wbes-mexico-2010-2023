#####################RESEARCH QUESTION###########################
#How has Mexico's business environment evolved for firms between
#2010→2023 and does it explain which firms grew and which didn't?
#################################################################

#0 Setting the packages
pkgs <- c(
  "tidyverse",  # a bundle of packages for data wrangling & plotting (dplyr, ggplot2, tidyr, readr, etc.)
  "haven",      # reads/writes Stata (.dta), SPSS (.sav) and SAS files
  "survey",     # the core package for complex survey design (the R equivalent of Stata's `svy` commands)
  "srvyr",      # a wrapper that lets you use `survey` with dplyr-style ("tidy") syntax
  "janitor",    # small helpers for cleaning messy data (e.g. tidying column names)
  "skimr",      # quick, readable summary statistics for a whole data frame
  "gtsummary",  # publication-style summary tables, including survey-weighted ones
  "labelled"   # codebook magic
)

library(tidyverse)
library(haven)
library(survey)
library(srvyr)
library(skimr)
library(gtsummary)
library(labelled)

#1 Loading the data
#wbesmex <- read_dta ("C:/Users/david/OneDrive/Documents/Work/WBES analysis/Mexico/Mexico _2010_2023_.dta")
#Cannot do the standard read_dta because I get an error when creating the codebook using look_for

# Codebook
wbesmex <- read_dta(".../Mexico _2010_2023_.dta", encoding = "windows-1252")
#above is to make the codebook work. It tells R to read the apostrophes in a certain way...
wbesmex_cb <- look_for(wbesmex)
view(wbesmex_cb)

dim(wbesmex)
# 2802 firms, 503 variables

#Quick look at firms we are working with
##variable of interest: panel - it says the year of interview, 2010, 2023, and 2010&2023
glimpse(wbesmex$panel) #same as str(wbesmex$panel)
table(wbesmex$panel)
summary(as_factor(wbesmex$panel)) #need to indicate factor (because "panel" is like a categorical variable)
                               #usually gives the 5 number summary plus mean
addmargins(table(wbesmex$panel, wbesmex$year))
# 1480 firms in 2010
# 1322 firms in 2023
# 868 firms in both 2010 and 2023

colSums(is.na(wbesmex[, c("panel", "a4a", "l1")])) #checking for NAs in some variables

#firm size

mean(wbesmex$l1[wbesmex$l1>0], na.rm = TRUE)
summary(wbesmex$l1[wbesmex$l1>0])
sum(wbesmex$l1 < 0, na.rm = TRUE) #only 1 negative value

#firm size by year
wbesmex %>%
  filter (l1 > 0, na.rm = TRUE) %>%
  group_by(year) %>%
  summarise (
    n = n(),
    mean_emps = mean (l1),
  )
#same as: aggregate(l1 ~ year, data = wbesmex, subset = l1 > 0, FUN = mean, na.rm = TRUE)

#sectors
table(as_factor(wbesmex$a4a), wbesmex$year)

#firm size by sector, only year == 2023
wbesmex %>%
  filter (l1 > 0, na.rm = TRUE) %>%
  filter (year == 2023, na.rm = TRUE) %>%
  group_by(a4a, year) %>%
  summarise(
    n = n(),
    mean_emps = mean(l1),
    sd_emps = sd(l1),
  ) %>%
  print (n = Inf)

#firm size by sector, only for panel == "2010,2023"
wbesmex %>%
  filter (l1 > 0, na.rm = TRUE) %>%
  filter (panel == "2010,2023", na.rm = TRUE) %>%
  group_by(a4a, year) %>%
  summarise(
    n = n(),
    mean_emps = mean(l1),
    sd_emps = sd(l1),
  ) %>%
  print (n = Inf)

wbesmex %>%
  filter(l1 > 0, na.rm = TRUE) %>%
  group_by(panel) %>%
  summarise (
    mean_emps = mean(l1)
  )

aggregate(l1 ~ panel, data = wbesmex, subset = l1 > 0, FUN = mean) # average firm size in each batch of ES
aggregate(l1 ~ as_factor(a4a), data = wbesmex, subset = l1 > 0, FUN = mean)
aggregate(year ~ panel, data = wbesmex, FUN = length) #BONUS - similar to creating a table with panel and year

#2 Variables of interest
vars_of_interest <- c(
  # identifiers / panel structure
  "idstd", "panelid", "id2010", "id2023", "year", "panel", "eligibility2023",
  # stratification / weights
  "a4a", "a6a", "a3a", "a3", "strata",
  "_2023_wstrict", "_2023_wmedian", "_2023_wweak",
  "_2010_w_weak_panadj", "_2010_w_median_panadj", "_2010_w_strict_panadj",
  # firm characteristics
  "b1", "a7", "b2a", "b2b", "b2c", "b2d", "b4", "b7", "b7a", "b5", "b8",
  # outcomes
  "l1", "l2", "d2", "n2a", "l10",
  # obstacles
  "c30a", "d30a", "d30b", "e30", "g30a", "h30", "i30",
  "j30a", "j30b", "j30c", "j30e", "j30f", "k30", "l30a", "l30b", "m1a",
  # supporting / mechanism
  "e11", "j3", "j7a", "j7b", "k21", "d3b", "d3c", "d12a", "d12b"
)

#Codebook of only vars of interest / display in console though
wbesmex_cb %>%
  filter(variable %in% vars_of_interest) %>%
  print(n = Inf)
# Sanitary check -- all variables of interest indeed included
setdiff(vars_of_interest, wbesmex_cb$variable) #all variables of interest included in the codebook above

#Keeping ONLY variables of interest
wbesmex_sub <- wbesmex %>%
  select(all_of(vars_of_interest)) #going from 503 variables to 59
dim(wbesmex_sub) #2802 rows, 59 columns

# Create Codebook in ENVIRONMENT
#wbesmex_cb is the codebook of entire dataset
wbesmex_sub_cb <- wbesmex_cb %>%
  filter(variable %in% vars_of_interest)

#This gives a pretty good summary of the data of interest
wbesmex_sub %>% skim()

#Codebook of the 59 variables chosen for analysis
wbesmex_sub_cb <- look_for(wbesmex_sub)
  view(wbesmex_sub_cb)

#3 Exploratory Analysis -- obstacle story
##might need to do some recoding here. As per codebook, there are various negatives, and already know that there are NAs
no_negatives <- function(x) {
  x <- zap_labels(x)
  ifelse(x < 0, NA, x) # values that are smaller than 0 are treated as NA. Just have to make sure that, for each variable when doing analysis, the NA is dropped
}
obstacle_vars <- c("c30a","d30a","d30b","e30","g30a","h30","i30",
                   "j30a","j30b","j30c","j30e","j30f","k30","l30a","l30b")
#Obstacles are ranked in severity from 0 - 4, higher = more severe.

#3.1 Mean  obstacle severity
#create a new df to work with
obstacle_means <- wbesmex %>%
  mutate(across(all_of(obstacle_vars), no_negatives)) %>% #calling function created earlier "no_negatives" for treatment of negative values
  group_by(year) %>%
  summarise(across(all_of(obstacle_vars), ~mean(.x, na.rm = TRUE))) %>%
  pivot_longer(-year, names_to = "obstacle", values_to = "mean_score")

ggplot(obstacle_means, aes(x = reorder(obstacle, mean_score), y = mean_score, fill = factor(year))) +
  geom_col(position = "dodge") +
  coord_flip() + #for horizontal bars
  labs(x = "Obstacle", y = "Mean severity (0–4)", fill = "Year")
#visually: j30f (How Much of An Obstacle: Corruption) and i30 (How Much of An Obstacle: Crime, Theft And Disorder?) appear to be the most concerning
#corruption continues to be the key obstacle, #crime, theft, and disorder grew in importance bw 2010-2023

##are there other obstacles worth looking at?
obstacle_means <- obstacle_means %>%
  mutate(diff = mean_score[year == 2023] - mean_score[year == 2010],
         .by = obstacle
         )
obstacle_means %>%
  filter(year == 2023) %>%
  arrange(desc(diff))
##visually:
ggplot(obstacle_means, aes(x = reorder(obstacle,diff), y = diff)) +
  geom_col()+
  coord_flip()+
  labs(x="Obstacle", y = "Difference 2023 vs 2010")
# g30a = access to land
# d30b = customs and trade regulations // won't dig into that one in this exercise
# k30 = access to finance
##Access to land is quite the issue in some parts of mexico // below is confirmed, especially in the south
aggregate(g30a ~ as_factor(a3a), data = wbesmex, subset = g30a >= 0, FUN = mean) # by region
aggregate(g30a ~ as_factor(a4a), data = wbesmex, subset = g30a >= 0, FUN = mean) # by sector
###Access to land, 2010 vs 2023 by region #no 2010 for South
wbesmex %>%
  filter (g30a > 0, na.rm = TRUE) %>%
  group_by(a3a = as_factor(a3a), year) %>%
  summarise(
    n = n(),
    mean_land = mean(g30a),
    sd_land = sd(g30a),
  ) %>%
  ggplot(aes(x = a3a, y = mean_land, fill = factor(year))) +
    geom_col(position = "dodge")+
    coord_flip() +
    labs(x = "Region", y = "Mean", fill = "Year")

##Access to finance as a constraint (k30) is a pretty interesting one from a policy standpoint #WHAT TO DO WITH IT?#

#3.1.1 Examining a little closer j30f (corruption) and i30 (crime/theft/disorder)
#BY SECTOR
sector_obstacle <- wbesmex %>%
  mutate(across(c(i30, j30f), no_negatives),
         sector = as_factor(a4a)) %>%
  group_by(year, sector) %>%
  summarise(crime = mean(i30, na.rm = TRUE),
            corruption = mean(j30f, na.rm = TRUE),
            .groups = "drop")
#chart
##First turn it to long format, with one column for the two obstacles /// this step is necessary because we are working with more than one obstacle and we will do everything in ONE chart
sector_obstacle_long <- sector_obstacle %>%
  pivot_longer(cols = c(crime, corruption), names_to = "obstacle", values_to = "mean_score")
##Creating the chart
ggplot(sector_obstacle_long, aes(x = factor(year), y = mean_score, fill = obstacle)) +
  geom_col(position = "dodge") +
  geom_text(aes(label = round(mean_score, 1)),
            position = position_dodge(width = 0.9),
            vjust = 0.5, size = 2.5) +
  facet_wrap(~ sector) +
  labs(x = "Year", y = "Mean severity (0–4)", fill = "Obstacle")

#BY REGION
region_obstacle <- wbesmex %>%
  mutate(
    across(c(i30, j30f), no_negatives),
    region = as_factor(a3a)
  ) %>%
  group_by(year, region) %>%
  summarise(
    crime = mean(i30, na.rm = TRUE),
    corruption = mean(j30f, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  pivot_longer(cols = c(crime, corruption), names_to = "obstacle", values_to = "mean_score")
#chart
ggplot(region_obstacle, aes(x = factor(year), y = mean_score, fill = obstacle)) +
  geom_col(position = "dodge") +
  geom_text(
    aes(label = round(mean_score, 1)),
    position = position_dodge(width = 0.9),
    vjust = -0.3, size = 2.5
  ) +
  facet_wrap(~ region) +
  labs(title = "Crime & Corruption by Region", x = "Year", y = "Mean severity (0–4)", fill = "Obstacle")
  ##When looking at the analysis by sector and by region, there are no surprises. These two issues became worse between 2010 and 2023 across the board.

#3.2 Biggest obstackle (m1a)
m1a_pct <- wbesmex %>%
  mutate(m1a_f = as_factor(m1a)) %>%
  filter(!m1a_f %in% c("Don't know (spontaneous)", "Does not apply"), !is.na(m1a_f)) %>%
  count(year, m1a_f) %>%
  mutate(pct = n / sum(n) * 100, .by = year)

ggplot(m1a_pct, aes(x = pct, y = reorder(m1a_f, pct * (year == 2023)), fill = factor(year))) + #telling it to reorder based on pct of 2023
  geom_col(position = "dodge") +
  labs(x = "% selecting as biggest obstacle", y = NULL, fill = "Year") +
  theme_minimal()
#Findings are consistent here. Corruption is the biggest obstacle reported in 2023, and crime/theft/disorder is the second biggest
#followed by access to finance. Interesting to see how informal sector competition went from the main obstacle in 2010 to a lesser one in 2023.

#which is the biggest obstacle in 2023, in each region
table(wbesmex$m1a) #no zeroes
sum(is.na(wbesmex$m1a)) #no NAs
m1a_region <- wbesmex %>%
  filter(year == 2023, m1a > 0) %>%
  mutate(
    region = as_factor(a3a),
    obstacle = as_factor(m1a)
  ) %>%
  count(region, obstacle) %>%
  mutate(pct = n / sum(n) * 100, .by = region) %>%
  slice_max(n, n = 1, by = region) %>%
  print (n = Inf)
#Corruption

#Conclusion for point #3
#every single sector shows the same pattern:
#corruption and crime both rising sharply from 2010 to 2023,
#landing in a tight band around 2.8–3.2 by 2023 regardless of sector.

##Now the main question of the analysis is whether a firm's initial obstacle perception (2010)
##predicts its subsequent growth (through 2023)
##in section 4 the question is answered
##But before, santiraty check to make sure that sectors match between 2010 and 2023
###Checking comparison at sector level
wbesmex %>%
  count(year, sector = as_factor(a4a)) %>%
  group_by(year) %>%
  mutate(pct = round(n / sum(n) * 100, 1))
#looks like it is ok

#4 Calculate employment growth (using variable l1)
panel_emp <- wbesmex %>%
  filter(panel == "2010,2023") %>%
  select(panelid, year, l1) %>% #tried to include region here (a3a) but it changes over time...
  pivot_wider(names_from = year, values_from = l1, names_prefix = "emp_")

panel_emp <- panel_emp %>%
  mutate(emp_growth_pct = (emp_2023 - emp_2010) / emp_2010 * 100)
skim(panel_emp$emp_growth_pct) #rather large SD
hist(panel_emp$emp_growth_pct, breaks = 30)
boxplot(panel_emp$emp_growth_pct)
#Outliers dont help here:
#For sakes of this exercise,
#let's correct using Davis-Haltiwanger growth rates growth = (emp_2023 - emp_2010) / ((emp_2023 + emp_2010) / 2)

panel_emp <- panel_emp %>%
  mutate(emp_growth_alt = ((emp_2023 - emp_2010) / ((emp_2023 + emp_2010) / 2)))
##Let's look at the distribution of the alternative metric of the growth rate
skim(panel_emp$emp_growth_alt)
hist(panel_emp$emp_growth_alt, breaks = 30)
boxplot(panel_emp$emp_growth_alt)
#much better

#4 Isolating the 2010 obstacle. The idea is to show how those that identified the obstacle of interest
#as the most pressing one in 2010 performed over time (in this case, using the employment growth metric)
##Let's grab the 2010 obstacles
obstacles_2010 <- wbesmex %>%
  filter(year == 2010, panel == "2010,2023") %>%
  mutate(across(all_of(obstacle_vars), no_negatives)) %>%
  select(panelid, all_of(obstacle_vars), sector = a4a, size = a6a) #rename a4a to sector, and a6a to size
##bring the obstacles to the employment growth df
panel_emp <- panel_emp %>%
  left_join(obstacles_2010, by = "panelid") #match obstacles_2010 by panelid to merge both dfs
glimpse (panel_emp) # WORKING WELL

#Correlation exercise
cor(panel_emp$i30, panel_emp$emp_growth_alt, use = "complete.obs") #-0.08 --> quite small, negligible likely
cor(panel_emp$j30f, panel_emp$emp_growth_alt, use = "complete.obs") #-0.09 --> also quite small, negligible likely
# adding "use = "complete.obs"" so that the analysis omits row where there is at least one NA..otherwise you get NA

ggplot(panel_emp, aes(x = i30, y = emp_growth_alt)) +
  geom_jitter(width = 0.1, alpha = 0.5) +
  geom_smooth(method = "lm") +
  labs(x = "Crime obstacle severity (2010)", y = "Employment growth, D-H (2010–2023)")
ggplot(panel_emp, aes(x = j30f, y = emp_growth_alt)) +
  geom_jitter(width = 0.1, alpha = 0.5) +
  geom_smooth(method = "lm") +
  labs(x = "Corruption obstacle severity (2010)", y = "Employment growth, D-H (2010–2023)")
#The visuals confirm the small correlations, with a very modest negative slope.
###
#Next step is to investigate by sector and size
#a small retail firm and a large manufacturer could have very different growth dynamics regardless
#of how they rate crime, and if obstacle severity also correlates with size/sector,
#that could be affecting the relationship bw these two variables in either direction
#It is worth noting that the sample is firms that were interviewed in both 2010 and 2023, so these could
#be more resilient, despite growth or lackthereof.
###

#4 simple multivariate regression
panel_emp <- panel_emp %>%
  mutate(sector_f = as_factor(sector),
         size_f = as_factor(size))
#Need to have sector and size as factors in the model, as they are categorical variables

model1 <- lm(emp_growth_alt ~ i30 + j30f + sector_f + size_f, data = panel_emp)
summary(model1)
nobs(model1) #number of obs= 429
##Controlling for sector and size, crime and corruption do not appear to affect firms' growth.

model2 <- lm(emp_growth_alt ~ i30 + sector_f + size_f, data = panel_emp)
summary(model2)
##Controlling for sector and size, crime does not appear to affect firms' growth.

model3 <- lm(emp_growth_alt ~ j30f + sector_f + size_f, data = panel_emp)
summary(model3)
##Controlling for sector and size, corruption does not appear to affect firms' growth.

###NOW... these are firms that were re-surveyed in 2023, so that alone reveals something interesting.

#visually, broken down by size -- nothing interesting either.
ggplot(panel_emp, aes(x = i30, y = emp_growth_alt)) +
  geom_jitter(width = 0.1, alpha = 0.5) +
  geom_smooth(method = "lm") +
  facet_wrap(~ size_f) +
  labs(x = "Crime obstacle severity (2010)", y = "Employment growth, D-H (2010–2023)")

ggplot(panel_emp, aes(x = j30f, y = emp_growth_alt)) +
  geom_jitter(width = 0.1, alpha = 0.5) +
  geom_smooth(method = "lm") +
  facet_wrap(~ size_f) +
  labs(x = "Corruption obstacle severity (2010)", y = "Employment growth, D-H (2010–2023)")

#Looking at attrition now
table(wbesmex$eligibility2023)

attrition_df <- wbesmex %>%
  filter(year == 2010) %>%
  mutate(across(c(i30, j30f), no_negatives),
         sector = as_factor(a4a),
         size = as_factor(a6a),
         attrited = ifelse(panel == "2010,2023", 0, 1),
         exited_business = ifelse(grepl("discontinued", eligibility2023, ignore.case = TRUE), 1, 0)) %>%
  select(panelid, i30, j30f, sector, size, attrited, exited_business, eligibility2023)
table(attrition_df$attrited) #1,046 attrited, 434 stayed in panel
table(attrition_df$exited_business) #110 confirmed bankruptices/discontinuations

#running Logit (logistic) regressions to estimate the probability of (i) attrition and (ii) exit
model_attrited <- glm(attrited ~ i30 + j30f + sector + size, data = attrition_df, family = binomial)
summary(model_attrited)

model_exit <- glm(exited_business ~ i30 + j30f + sector + size, data = attrition_df, family = binomial)
summary(model_exit)
