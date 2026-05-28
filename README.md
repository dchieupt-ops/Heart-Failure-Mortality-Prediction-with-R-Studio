# Heart Failure Mortality Prediction - Predictive Business Analytics

An end-to-end predictive analytics project that leverages machine learning classification models to predict the mortality likelihood of heart failure patients during their follow-up period based on clinical demographics and pre-existing conditions.

*Developed as part of the OPMA 419 (Predictive Models in Business Analytics) course at the Haskayne School of Business, University of Calgary.*

---

## 📌 Project Overview
Heart failure affects over 64 million people globally. Early identification of high-risk patients can help clinicians prioritize intensive care interventions and optimize hospital resource allocation. 

This project aims to solve a key business and clinical problem: 
> **"Based on a patient's age, sex, and pre-existing conditions (anemia, diabetes, hypertension, and smoking status), how likely is that patient to die during the clinical follow-up period?"**

### Key Findings:
* **Top Performing Model:** Logistic Regression achieved the highest Area Under the Curve (**AUC = 0.704**), proving to be the most reliable and clinical-interpretable model for screening.
* **Critical Risk Factor Combination:** Patients **over the age of 65** who have **high blood pressure** and are **current smokers** exhibit the highest predicted mortality probability.

---

## 📊 Dataset Description
* **Source:** [UCI Machine Learning Repository - Heart Failure Clinical Records](https://archive.ics.uci.edu/dataset/519/heart+failure+clinical+records) (Chicco & Jurman, 2020).
* **Sample Size:** 299 patients (No missing values).
* **Target Variable:** `DEATH_EVENT` (0 = Survived, 1 = Deceased).
* **Selected Features for Modeling:** `age`, `anaemia`, `diabetes`, `high_blood_pressure`, `sex`, `smoking`.

---

## 🛠️ Tech Stack & Methodology
* **Language:** R
* **Libraries used:** `tidyverse`, `caret`, `rpart`, `rpart.plot`, `randomForest`, `pROC`, `ggplot2`
* **Models Evaluated:**
  * Logistic Regression (Primary baseline & recommended model)
  * Decision Tree
  * Random Forest

---

## 📂 Repository Structure
To replicate or review the analysis, you can explore the files structured as follows:

├── heart_failure_data.csv          # Cleaned dataset from UCI Repository
├── Heart_Failure_Code.R            # R Script containing Data Pre-processing, Modeling & Evaluation
├── OPMA 419 Final report.pdf       # Comprehensive analytical research report
├── Heart_Failure_Presentation.pptx # Executive team presentation deck
└── README.md                       # Documentation (This file)
