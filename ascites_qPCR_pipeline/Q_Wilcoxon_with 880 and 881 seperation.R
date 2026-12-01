library(readr)
library(dplyr)
library(tidyr)
library(ggplot2)

#importing the dataset into a dataframe
setwd("C:/Users/addyj/OneDrive/Documents/Taxonomic Analysis Visualisation")

raw_data <- read_csv("16s_ASCITES_Cq values graph_1.csv")


#data columns are elongated and columns are renamed for consistency and ease

raw_long <- raw_data %>%
  pivot_longer(cols = c(R1, R2),
               names_to = "replicate",
               values_to = "cq") %>%
  mutate(
    type = case_when(
      Tags == "880_clinical" ~ "880_clinical",
      Tags == "881_clinical" ~ "881_clinical",
      Tags == "ntc"          ~ "ntc",
      Tags == "pc"           ~ "positive"
    ),
    speed = case_when(
      `Speed (xg)` == "UD" ~ "UD",
      TRUE                 ~ `Speed (xg)`
    )
  ) %>%
  select(sample = Sample, speed, type, cq)


# Summary statistics (mean and standard deviation) are calculated

summary_data <- raw_long %>%
  group_by(sample, speed, type) %>%
  summarise(
    mean_cq = mean(cq, na.rm = TRUE),
    sd_cq   = sd(cq, na.rm = TRUE),
    .groups = "drop"
  )


# Wilcoxon tests for each sample and control at every speed

speeds <- c("UD", "400", "800", "1200", "1600", "2000")

wilcox_results <- data.frame()

for (spd in speeds) {
  
  # 880 vs NTC
  data_880_ntc <- raw_long %>%
    filter((type == "880_clinical" & speed == spd) | type == "ntc")
  
  if (nrow(data_880_ntc) >= 4) {
    p_880_ntc <- wilcox.test(cq ~ type, data = data_880_ntc)$p.value
  } else {
    p_880_ntc <- NA
  }
  
  # 881 vs NTC
  data_881_ntc <- raw_long %>%
    filter((type == "881_clinical" & speed == spd) | type == "ntc")
  
  if (nrow(data_881_ntc) >= 4) {
    p_881_ntc <- wilcox.test(cq ~ type, data = data_881_ntc)$p.value
  } else {
    p_881_ntc <- NA
  }
  
  # 880 vs PC
  data_880_pc <- raw_long %>%
    filter((type == "880_clinical" & speed == spd) | type == "positive")
  
  if (nrow(data_880_pc) >= 4) {
    p_880_pc <- wilcox.test(cq ~ type, data = data_880_pc)$p.value
  } else {
    p_880_pc <- NA
  }
  
  # 881 vs PC
  data_881_pc <- raw_long %>%
    filter((type == "881_clinical" & speed == spd) | type == "positive")
  
  if (nrow(data_881_pc) >= 4) {
    p_881_pc <- wilcox.test(cq ~ type, data = data_881_pc)$p.value
  } else {
    p_881_pc <- NA
  }
  
  wilcox_results <- rbind(
    wilcox_results,
    data.frame(
      speed                 = spd,
      p_880_vs_ntc          = p_880_ntc,
      p_881_vs_ntc          = p_881_ntc,
      p_880_vs_pc           = p_880_pc,
      p_881_vs_pc           = p_881_pc
    )
  )
}

print("Wilcoxon p-values by speed:")
print(wilcox_results)


# Preparing dataset for plotting

# make sure speeds are ordered factors for plotting
summary_data <- summary_data %>%
  mutate(speed_factor = factor(speed, levels = speeds))

wilcox_results <- wilcox_results %>%
  mutate(speed_factor = factor(speed, levels = speeds))

summary_data <- summary_data %>%
  mutate(
    type = dplyr::recode(
      type,
      "880_clinical" = "Ascites_Sample1",
      "881_clinical" = "Ascites_Sample2",
      "ntc" = "NTC",
      "positive" = "PC"
    )
  )


# building p value dispalying text for each speed
wlabels <- wilcox_results %>%
  mutate(
    label = paste0(
      "S1 vs NTC: p=", signif(p_880_vs_ntc, 2), "\n",
      "S2 vs NTC: p=", signif(p_881_vs_ntc, 2), "\n",
      "S1 vs PC:  p=", signif(p_880_vs_pc, 2), "\n",
      "S2 vs PC:  p=", signif(p_881_vs_pc, 2)
    )
  )

# determinign height of tallest bar for effective graph
y_max <- max(summary_data$mean_cq + summary_data$sd_cq, na.rm = TRUE)

#plotting graph with wilcoxon rank sum test p values.
p <- ggplot(summary_data,
            aes(x = speed_factor, y = mean_cq, fill = type)) +
  geom_col(position = position_dodge(0.8), width = 0.7, alpha = 0.8) +
  geom_errorbar(
    aes(ymin = mean_cq - sd_cq, ymax = mean_cq + sd_cq),
    position = position_dodge(0.8), width = 0.2
  ) +
  geom_text(
    data = wlabels,
    aes(x = speed_factor,
        y = y_max + 1,      
        label = label),
    inherit.aes = FALSE,
    size = 2.8,
    vjust = 0
  ) +
  labs(
    x = "Centrifugation Speed (xg)",
    y = "Mean Cq Value",
    title = "Ascites_Sample1 & Ascites_Sample2 Cq values vs. Controls",
    fill = "Sample Type"
  ) +
  scale_fill_manual(
    values = c(
      "Ascites_Sample1" = "orange",
      "Ascites_Sample2" = "tomato",
      "NTC"             = "grey",
      "PC"        = "forestgreen"
    )
  ) +
  coord_cartesian(ylim = c(0, y_max + 5)) +  # leave room for text
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

#printing plot
print(p)
