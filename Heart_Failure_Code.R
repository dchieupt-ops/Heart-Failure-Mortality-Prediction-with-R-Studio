library(tidyverse)
library(caret)
library(rpart)
library(rpart.plot)
library(randomForest)
library(pROC)
library(ggplot2)

set.seed(99)


cat("Dataset dimensions:", nrow(df), "x", ncol(df), "\n")
cat("Death rate:", mean(df$DEATH_EVENT), "\n")
str(df)
summary(df)


features <- c("age", "anaemia", "diabetes", "high_blood_pressure", "sex", "smoking")
df_model <- df[, c(features, "DEATH_EVENT")]

# Convert binary variables to factors
binary_vars <- c("anaemia", "diabetes", "high_blood_pressure", "sex", "smoking", "DEATH_EVENT")
df_model[binary_vars] <- lapply(df_model[binary_vars], factor)

# Rename DEATH_EVENT levels for caret compatibility
levels(df_model$DEATH_EVENT) <- c("Survived", "Deceased")

cat("\nClass distribution:\n")
print(table(df_model$DEATH_EVENT))



# 4a. Age distribution by outcome
ggplot(df_model, aes(x = age, fill = DEATH_EVENT)) +
  geom_histogram(bins = 20, alpha = 0.7, position = "identity") +
  scale_fill_manual(values = c("Survived" = "#065A82", "Deceased" = "#E87040")) +
  labs(title = "Age Distribution by Patient Outcome",
       x = "Age (years)", y = "Count", fill = "Outcome") +
  theme_minimal()

# 4b. Mortality rate by condition
df_numeric <- df[, c(features, "DEATH_EVENT")]
cond_summary <- df_numeric %>%
  pivot_longer(cols = c(anaemia, diabetes, high_blood_pressure, smoking),
               names_to = "condition", values_to = "has_condition") %>%
  group_by(condition, has_condition) %>%
  summarise(death_rate = mean(DEATH_EVENT), .groups = "drop") %>%
  mutate(has_condition = factor(has_condition, labels = c("No", "Yes")))

ggplot(cond_summary, aes(x = condition, y = death_rate * 100, fill = has_condition)) +
  geom_col(position = "dodge", width = 0.6) +
  scale_fill_manual(values = c("No" = "#4a9aba", "Yes" = "#E87040")) +
  labs(title = "Mortality Rate by Pre-Existing Condition",
       x = "Condition", y = "Mortality Rate (%)", fill = "Has Condition") +
  theme_minimal()


# 75% training / 25% testing, stratified by DEATH_EVENT
train_idx <- createDataPartition(df_model$DEATH_EVENT, p = 0.8, list = FALSE)
train_set <- df_model[train_idx, ]
test_set  <- df_model[-train_idx, ]

cat("\nTraining set size:", nrow(train_set))
cat("\nTest set size:", nrow(test_set), "\n")


ctrl <- trainControl(
  method          = "cv",
  number          = 5,
  classProbs      = TRUE,
  summaryFunction = twoClassSummary,
  savePredictions = "final"
)

# 6a. LOGISTIC REGRESSION 
lr_model <- train(
  DEATH_EVENT ~ .,
  data      = train_set,
  method    = "glm",
  family    = "binomial",
  trControl = ctrl,
  metric    = "ROC",
  preProcess = c("center", "scale")
)
print(lr_model)

# Coefficients
cat("\nLogistic Regression Coefficients (Odds Ratios):\n")
print(exp(coef(lr_model$finalModel)))

# 6b. DECISION TREE
dt_grid <- expand.grid(cp = seq(0.01, 0.1, by = 0.01))
dt_model <- train(
  DEATH_EVENT ~ .,
  data      = train_set,
  method    = "rpart",
  trControl = ctrl,
  tuneGrid  = dt_grid,
  metric    = "ROC"
)
print(dt_model)
rpart.plot(dt_model$finalModel, type = 4, extra = 104,
           main = "Decision Tree Heart Failure Mortality")

#6c. RANDOM FOREST 
rf_grid <- expand.grid(mtry = c(2, 3, 4))
rf_model <- train(
  DEATH_EVENT ~ .,
  data      = train_set,
  method    = "rf",
  trControl = ctrl,
  tuneGrid  = rf_grid,
  metric    = "ROC",
  ntree     = 200
)
print(rf_model)

# Feature importance
varImpPlot(rf_model$finalModel, main = "Random Forest Variable Importance")

# 7. MODEL EVALUATION
evaluate_model <- function(model, test_data, model_name, scale_data = FALSE) {
  if (scale_data) {
    preds <- predict(model, test_data)
    probs <- predict(model, test_data, type = "prob")[, "Deceased"]
  } else {
    preds <- predict(model, test_data)
    probs <- predict(model, test_data, type = "prob")[, "Deceased"]
  }

  cm  <- confusionMatrix(preds, test_data$DEATH_EVENT, positive = "Deceased")
  auc <- roc(test_data$DEATH_EVENT, probs, levels = c("Survived", "Deceased"))$auc

  cat("\n========", model_name, "========\n")
  print(cm)
  cat("AUC:", round(auc, 4), "\n")

  return(list(model = model, preds = preds, probs = probs, cm = cm, auc = auc))
}

lr_results <- evaluate_model(lr_model, test_set, "Logistic Regression")
dt_results <- evaluate_model(dt_model, test_set, "Decision Tree")
rf_results <- evaluate_model(rf_model, test_set, "Random Forest")

#8. ROC CURVE COMPARISON
roc_lr <- roc(test_set$DEATH_EVENT, lr_results$probs,
              levels = c("Survived", "Deceased"), quiet = TRUE)
roc_dt <- roc(test_set$DEATH_EVENT, dt_results$probs,
              levels = c("Survived", "Deceased"), quiet = TRUE)
roc_rf <- roc(test_set$DEATH_EVENT, rf_results$probs,
              levels = c("Survived", "Deceased"), quiet = TRUE)

plot(roc_lr, col = "#065A82", lwd = 2.5,
     main = "ROC Curves Model Comparison")
plot(roc_dt, col = "#E87040", lwd = 2.5, add = TRUE)
plot(roc_rf, col = "#2E8B57", lwd = 2.5, add = TRUE)
legend("bottomright",
       legend = c(paste0("Logistic Regression (AUC=", round(auc(roc_lr),3), ")"),
                  paste0("Decision Tree (AUC=",       round(auc(roc_dt),3), ")"),
                  paste0("Random Forest (AUC=",       round(auc(roc_rf),3), ")")),
       col  = c("#065A82","#E87040","#2E8B57"),
       lwd  = 2.5, cex = 0.85)




