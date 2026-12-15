library(tidyverse)
library(here)
library(gtsummary)

hosp <- readRDS(here("output", "hosp_clean.rds"))

table1 <- hosp |>
  select(sex, age, age_group, region, admission_type, case_type,
         los_days, icd_chapter, outcome) |>
  tbl_summary(by = sex) |>
  add_overall() |>
  add_p(test = list(region ~ "chisq.test"))  
table1

as_gt(table1) |> gt::gtsave(here("output", "table1.html"))

los_case <- hosp |>
  group_by(case_type) |>
  summarise(n = n(),
            median = median(los_days),
            q1 = quantile(los_days, 0.25),
            q3 = quantile(los_days, 0.75),
            mean = mean(los_days))
los_case

wilcox.test(los_days ~ case_type, data = hosp)

wilcox.test(los_days ~ case_type, data = filter(hosp, !los_flag))

los_icd <- hosp |>
  group_by(icd_chapter) |>
  summarise(n = n(), median = median(los_days), mean = mean(los_days)) |>
  arrange(desc(median))
los_icd

write_csv(los_case, here("output", "los_by_case_type.csv"))
write_csv(los_icd, here("output", "los_by_icd_chapter.csv"))
