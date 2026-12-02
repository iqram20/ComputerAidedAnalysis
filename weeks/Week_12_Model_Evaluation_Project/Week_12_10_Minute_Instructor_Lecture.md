# Week 12 — 10-Minute Instructor Lecture
## Model Evaluation, Cross-Validation, and Final Test Data

**Course:** ESC 113 — Computer Aided Analysis for Engineering  
**Instructor:** Iqram Hussain, PhD  
**Lecture Length:** ~10 minutes  
**Primary Tool:** MATLAB Live Editor  

---

## Lecture Goal

By the end of this short lecture, students should understand:

1. why we separate development data from the final test set;
2. what cross-validation does;
3. what a hyperparameter is;
4. how to compare models fairly;
5. why final test evaluation should happen only after model selection.

---

# Minute 0–1 — Start with the Main Question

### Say to students

> Today we are not learning a completely new model. We are learning how to decide whether a model is actually trustworthy.

Suppose we want to predict **concrete compressive strength** from:

- cement content;
- water content;
- aggregate content;
- superplasticizer;
- curing age.

We may try several models:

- linear regression;
- decision tree;
- bagged ensemble.

The important question is:

> **How do we choose the best model without accidentally using the final test data to help us choose?**

---

# Minute 1–3 — Training, Validation, and Test Data

Write this on the board:

```text
Complete Dataset
      |
      v
Development Data -------- Final Test Data
      |
      v
Cross-Validation
      |
      v
Model Selection / Tuning
      |
      v
Chosen Model
      |
      v
Final Test Evaluation
```

### Explain

The **development data** are used to:

- fit models;
- compare models;
- tune hyperparameters.

The **final test data** are used only after those decisions are complete.

### Key sentence

> The test set should behave like a future engineering dataset that the model has never seen.

### Quick question to students

**Question:** If I check the test RMSE after every model change, is the test set still truly unseen?

**Expected answer:** No.

---

# Minute 3–5 — What Cross-Validation Does

### Explain

Suppose we have development data but do not want model selection to depend on one lucky split.

We can use **5-fold cross-validation**.

```text
Development Data

Fold 1 -> validation
Folds 2–5 -> training

Fold 2 -> validation
Other folds -> training

...

Repeat until every fold has been used for validation.
```

Each observation gets evaluated when it was not used to fit that fold's model.

### MATLAB Example

```matlab
model = fitrtree(Xdev,ydev,'MaxNumSplits',8);

cvModel = crossval(model,'KFold',5);

cvPred = kfoldPredict(cvModel);

cvRMSE = sqrt(mean((ydev-cvPred).^2));
```

### Explain the code

- `fitrtree` creates the regression tree.
- `crossval(...,'KFold',5)` creates five validation folds.
- `kfoldPredict` gives cross-validated predictions.
- RMSE measures prediction error on the held-out folds.

### Quick question

**Question:** Why is cross-validation better than judging a model only by training error?

**Expected answer:** Because training error tells us how well the model fits data it already saw, while cross-validation estimates performance on unseen development observations.

---

# Minute 5–7 — Hyperparameters and Overfitting

### Explain

A **hyperparameter** is a model setting we choose before or during training.

For a decision tree:

```matlab
'MaxNumSplits'
```

controls tree complexity.

Example:

```matlab
smallTree = fitrtree(Xdev,ydev,'MaxNumSplits',3);

largeTree = fitrtree(Xdev,ydev,'MaxNumSplits',30);
```

A very small tree may **underfit**.

A very large tree may **overfit**.

Write:

```text
Underfitting:
Training error high
Validation error high

Overfitting:
Training error very low
Validation error much higher
```

### Simple engineering interpretation

A model that memorizes the training mixtures may fail when we give it a new concrete mixture.

### Quick question

**Question:** Should we choose the tree with the smallest training RMSE?

**Expected answer:** Not necessarily. We should look at cross-validated performance.

---

# Minute 7–9 — Compare Models Fairly

Suppose MATLAB gives:

```text
Model              CV RMSE
---------------------------
Linear             6.2 MPa
Tree               4.8 MPa
Ensemble           4.3 MPa
```

Ask students:

> Which model appears best based only on CV RMSE?

Expected answer:

> The ensemble.

Then explain:

But model choice should also consider:

- interpretability;
- stability;
- computational cost;
- engineering plausibility.

### Example

If the ensemble improves RMSE only from **4.8 MPa to 4.3 MPa**, but the tree is much easier to explain, an engineer may still prefer the tree in some applications.

### Key sentence

> The lowest error is important, but it is not the only engineering criterion.

---

# Minute 9–10 — Final Test Evaluation

Only after model selection do we use the final test set.

### MATLAB Example

```matlab
ypred = predict(finalModel,Xtest);

MAE = mean(abs(ytest-ypred));

RMSE = sqrt(mean((ytest-ypred).^2));

R2 = 1 - ...
    sum((ytest-ypred).^2) / ...
    sum((ytest-mean(ytest)).^2);
```

### Explain

Report:

- MAE;
- RMSE;
- R²;
- actual-vs-predicted plot;
- residuals;
- largest errors.

### Final message to students

> A good machine-learning model is not the model that performs best on training data. A good model is one that generalizes to unseen engineering conditions.

---

# 2-Minute MATLAB Demo After the Lecture

If time allows, run this short example:

```matlab
rng(42)

cv = cvpartition(length(y),'HoldOut',0.20);

devIdx = training(cv);
testIdx = test(cv);

Xdev = X(devIdx,:);
ydev = y(devIdx);

Xtest = X(testIdx,:);
ytest = y(testIdx);

treeModel = fitrtree(Xdev,ydev,'MaxNumSplits',8);

cvTree = crossval(treeModel,'KFold',5);
cvPred = kfoldPredict(cvTree);

cvRMSE = sqrt(mean((ydev-cvPred).^2));

fprintf('5-fold CV RMSE = %.2f MPa\n',cvRMSE)
```

Then ask:

> Have we used the final test set yet?

Expected answer:

> No.

That is the most important concept of Week 12.

---

# Quick Board Summary

Write these three lines before ending:

```text
Development data -> train, compare, tune

Cross-validation -> estimate generalization during development

Final test set -> evaluate once after model selection
```

---

# Three Fast Questions for Students

### 1.
What is the purpose of cross-validation?

**Expected answer:** To estimate model performance on unseen development data and support model selection.

### 2.
Give one example of a hyperparameter.

**Expected answer:** `MaxNumSplits`, minimum leaf size, or number of learning cycles.

### 3.
Why should the final test set remain untouched during tuning?

**Expected answer:** To preserve an unbiased estimate of final generalization performance.

---

# Instructor Closing Line

> In engineering machine learning, a trustworthy workflow is just as important as the model itself.

---

# Required Laboratory Work and Submission

After the lecture, students must complete the Week 12 laboratory activities using the course GitHub materials.

## Required Files

Use:

- [Week 12 MATLAB Live Editor Class File](Week_12_Live_Editor_Classwork.m)
- [Week 12 Student Classwork Guide](Classwork_Week_12.md)

## Required Laboratory Tasks

Students must complete the following:

1. compare linear regression, regression tree, and bagged ensemble models using cross-validation;
2. report cross-validated MAE and RMSE;
3. tune `MaxNumSplits` using development data only;
4. create the training-RMSE versus cross-validated-RMSE plot;
5. compare 5-fold and 10-fold cross-validation;
6. evaluate the selected model on the final test set;
7. report final-test MAE, RMSE, and R²;
8. create an actual-versus-predicted plot;
9. create a residual plot and identify the largest prediction error;
10. report and interpret the top three predictor-importance values;
11. correct the data-leakage example;
12. write the required engineering interpretation and exit-ticket responses.

## Submission Requirements

Submit the completed laboratory work through **Brightspace**.

Students must submit:

- one completed MATLAB file: `.m` or `.mlx`;
- all requested MATLAB code and written responses inside the file;
- generated figures must be reproducible when the file is run.

### File Naming

Use:

```text
LastName_FirstName_ESC113_Week12_Lab.m
```

or, for a Live Script:

```text
LastName_FirstName_ESC113_Week12_Lab.mlx
```

## Submission Standard

Before submitting, verify that:

- the file runs without errors;
- all classwork sections are completed;
- plots include titles, axis labels, and units;
- numerical results include appropriate units;
- the final test set is not used during model tuning;
- written interpretations are in the student's own words;
- the student's name is included at the top of the file.

Incomplete files or files that do not run should be corrected before submission.
