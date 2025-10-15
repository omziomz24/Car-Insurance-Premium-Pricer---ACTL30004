# Actuarial Statistics: Car Insurance Pure Premium Pricer

This repository contains the complete R project for ACTL30004 (Actuarial Statistics) assignment, focused on building a data-driven pure premium model for car insurance and deploying it as an interactive web application.

## Live Demo

[**>> Click here to access the live Car Insurance Premium Pricer dashboard <<**](https://oamin.shinyapps.io/Car_Insurance_Premium_Pricer_Omar/)

## Project Overview

The primary goal of this project was to develop a robust and justifiable pricing model for car insurance based on a provided dataset of policyholder information. The final output is a pure premium, which represents the expected cost of claims for a given risk profile.

The project involved a rigorous analytical process, including:

1.  **Data Preparation & Validation:** Cleaning the dataset and addressing statistical issues like multicollinearity and missing values.
2.  **Generalised Linear Models (GLM):** Developing a two-part model for claim frequency and severity using GLMs.
3.  **Advanced Problem-Solving:** Engineering a hybrid model to resolve a counter-intuitive statistical result using a data-driven optimisation process.
4.  **Dashboard Development:** Building a user-friendly interactive dashboard with R Shiny to allow for dynamic premium quoting.
5.  **Reporting:** A comprehensive 3-page report detailing the analysis and model decisions and justifications.

## The Analytical Journey

The final model was the result of a multi-stage, iterative process that followed a professional workflow.

### 1. The Goal: Modelling the Pure Premium

The pure premium was modelled using a standard two-part framework, which assumes that the factors driving the likelihood of a claim are different from those driving its cost.

**Pure Premium = Expected Claim Frequency × Expected Claim Severity × Accident Loading**

Two separate GLMs were developed to estimate the statistical components, and a deterministic loading factor was created to handle a statistically problematic variable.

### 2. The Hybrid Model: A Sophisticated Solution

A significant challenge was a persistent, counter-intuitive negative coefficient for the `past_accidents` variable in the frequency model (as the negative coefficient implied the more past accidents a policyholder has had the less their premium should be), caused by a deep confounding effect from `driving_experience`. To solve this, a hybrid model was developed:

1.  **Removing the Problematic Factor:** The `past_accidents` variable was removed from the main GLM to create a stable and interpretable base model.
2.  **Hyperparameter Tuning:** To create a logical and data-driven loading table for accident history, a **5-fold cross-validation** was used to find the optimal, **monotonically increasing** loading factors. This technique searched for the loading values that minimised the average RMSE on unseen data while respecting the rule that more past accidents must lead to higher risk.
3.  **Loading Table Smoothing:** The cross-validation revealed a strong signal for the first accident but a weaker signal for subsequent ones. A final judgment was applied using a **smoothing** technique, where the final loading table was anchored by the data's strongest signal and constrained by a logical, conservative increment for less certain factors.

### 3. Final Validation

The final hybrid model was validated on a 80/20 validation test split, where it demonstrated strong predictive accuracy. The model's Root Mean Squared Error (RMSE) was significantly lower than that of a naive baseline model, confirming its predictive value.

## The Final Deliverables

### The Pricing Dashboard (Shiny App)

The final model is implemented in a professional and user-friendly R Shiny application (`app.R`).

* **User-Friendly UI:** The dashboard includes input controls for all original predictors, making it feel like a real-world quoting tool.
* **Robust Logic:** The server-side logic correctly implements the two-part GLM and the final, justified accident loading table.

### The Report

A 3-page PDF report (`report.pdf`) details of the entire analysis, providing non-technical insights in an executive summary and full technical justifications for all modelling decisions, challenges, and solutions.
