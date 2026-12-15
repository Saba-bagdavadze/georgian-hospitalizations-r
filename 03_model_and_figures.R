library(tidyverse)
library(here)
library(broom)

hosp <- readRDS(here("output", "hosp_clean.rds"))

table(hosp$case_type, hosp$died)

emerg <- hosp |>
  filter(case_type == "Emergency") |>
  mutate(age10 = age / 10)

model <- glm(died ~ age10 + sex + ambulance, family = binomial, data = emerg)
summary(model)

or_table <- tidy(model, exponentiate = TRUE, conf.int = TRUE) |>
  filter(term != "(Intercept)") |>
  mutate(label = recode(term,
    age10        = "Age (per 10 years)",
    sexFemale    = "Female (vs male)",
    ambulanceYes = "Arrived by ambulance (vs other)"
  ))
or_table

write_csv(or_table, here("output", "mortality_or.csv"))

n_flagged <- sum(hosp$los_flag)
max_los <- max(hosp$los_days)
hosp_plot <- filter(hosp, !los_flag)

p1 <- ggplot(hosp_plot, aes(x = reorder(icd_chapter, los_days, median), y = los_days)) +
  geom_boxplot() +
  scale_y_log10() +
  coord_flip() +
  labs(title = "Length of stay by ICD-10 chapter",
       x = NULL, y = "Length of stay (days, log scale)",
       caption = paste0("Excludes ", n_flagged, " flagged long stays ",
                        "(>365 days, or >60 days outside mental health), ",
                        "including one of ", format(max_los, big.mark = ","), " days.")) +
  theme_minimal()
p1
ggsave(here("output", "los_by_icd_chapter.png"), p1,
       width = 7, height = 5, bg = "white")

p2 <- ggplot(or_table, aes(x = estimate, y = label)) +
  geom_point() +
  geom_errorbar(aes(xmin = conf.low, xmax = conf.high), width = 0.2, orientation = "y") +
  geom_vline(xintercept = 1, linetype = "dashed") +
  scale_x_log10() +
  labs(title = "Odds of death, emergency admissions",
       x = "Odds ratio (log scale)", y = NULL) +
  theme_minimal()
p2
ggsave(here("output", "mortality_or.png"), p2,
       width = 7, height = 3, bg = "white")
