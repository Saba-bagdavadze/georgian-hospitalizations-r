library(tidyverse)
library(here)

hosp <- read_csv(here("data", "raw", "Hospitalization_en.csv"))

glimpse(hosp)
summary(hosp)

hosp <- hosp |>
  rename(age = age_years,
         los_days = bed_days_total,
         icd10 = main_diagnosis_icd10) |>
  mutate(
    sex = factor(sex, levels = c(1, 2), labels = c("Male", "Female")),
    case_type = factor(case_type, levels = c("Planned", "Emergency")),
    died = ifelse(outcome == "Died", 1, 0),
    ambulance = ifelse(admission_type == "Ambulance", "Yes", "No"),
    age_group = cut(age, breaks = c(-Inf, 17, 44, 64, Inf),
                    labels = c("0-17", "18-44", "45-64", "65+")),
    icd_letter = substr(icd10, 1, 1)
  )

hosp <- hosp |>
  mutate(icd_chapter = case_when(
    icd_letter == "I" ~ "Circulatory",
    icd_letter == "J" ~ "Respiratory",
    icd_letter == "U" ~ "COVID-19",
    icd_letter == "O" ~ "Pregnancy",
    icd_letter == "K" ~ "Digestive",
    icd_letter == "F" ~ "Mental",
    icd_letter %in% c("S", "T") ~ "Injury",
    TRUE ~ "Other"
  ))

colSums(is.na(hosp))         
sum(duplicated(hosp$id))      
range(hosp$age)
range(hosp$los_days)

table(hosp$sex[hosp$icd_letter == "O"])

hosp |> filter(los_days > 60) |> arrange(desc(los_days)) |>
  select(id, age, los_days, icd10, outcome)

hosp <- hosp |>
  mutate(los_flag = los_days > 365 | (los_days > 60 & icd_letter != "F"))
sum(hosp$los_flag)

nrow(hosp)
table(hosp$sex)
table(hosp$case_type, hosp$died)
table(hosp$icd_chapter)

saveRDS(hosp, here("output", "hosp_clean.rds"))
