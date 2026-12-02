# Week 12 Classwork — Model Evaluation, Tuning, and Engineering ML Project

## Learning Objectives

By the end of class, students should be able to:

1. distinguish training/development data from the final test set;
2. explain why the final test set should not be used repeatedly during model selection;
3. perform 5-fold cross-validation in MATLAB;
4. compare linear, tree, and ensemble regression models;
5. tune a tree hyperparameter using development data only;
6. identify overfitting and underfitting from training and cross-validated error;
7. calculate MAE, RMSE, and R² on a final test set;
8. interpret residuals and large prediction errors;
9. inspect feature importance without claiming causation;
10. summarize an engineering ML workflow in a reproducible way.

---

## Primary MATLAB File

Open:

[Week_12_Live_Editor_Classwork.m](Week_12_Live_Editor_Classwork.m)

Run one `%%` section at a time.

Do not run the entire file without reading the explanation and interpreting the output.

---

## Part 1 — Data Roles

Using the workflow in the MATLAB file, identify the role of each dataset.

| Dataset | Main Purpose |
|---|---|
| Development data | Fit candidate models and perform cross-validation |
| Validation / CV folds | Compare models and hyperparameters |
| Final test set | One-time final evaluation |

### Class Question

Why is repeatedly checking the test-set RMSE while tuning a model considered poor practice?

Write 2–3 sentences.

---

## Part 2 — Compare Candidate Models

Run the sections for:

- linear regression;
- regression tree;
- bagged ensemble.

Record the cross-validated results.

| Model | CV MAE (MPa) | CV RMSE (MPa) |
|---|---:|---:|
| Linear Regression |  |  |
| Regression Tree |  |  |
| Bagged Ensemble |  |  |

### Interpretation

Answer:

1. Which model has the lowest CV RMSE?
2. Which model is easiest to interpret?
3. Is the most accurate model automatically the best engineering model?
4. What other factors should be considered?

---

## Part 3 — Hyperparameter Tuning

Use:

```matlab
splitValues = [2 3 5 10 15 20 30];
```

For each value:

1. fit a regression tree;
2. perform 5-fold CV;
3. calculate CV RMSE;
4. store the result;
5. identify the best value.

Record:

- Best `MaxNumSplits`: ______
- Best CV RMSE: ______ MPa

### Interpretation

Does increasing tree complexity always improve cross-validated performance?

Explain briefly.

---

## Part 4 — Overfitting and Underfitting

Plot:

- training RMSE;
- cross-validated RMSE;

against `MaxNumSplits`.

### Questions

1. What happens to training error as the tree becomes more complex?
2. What happens to cross-validated error?
3. Which pattern suggests overfitting?
4. Which pattern suggests underfitting?

---

## Part 5 — 5-Fold vs 10-Fold Cross-Validation

Create both:

```matlab
cv5 = crossval(modelForCV,'KFold',5);
cv10 = crossval(modelForCV,'KFold',10);
```

Use `kfoldPredict` for both.

Calculate:

- 5-fold RMSE;
- 10-fold RMSE.

| CV Method | RMSE (MPa) |
|---|---:|
| 5-fold |  |
| 10-fold |  |

### Question

Why might the two estimates differ slightly?

---

## Part 6 — Final Test Evaluation

After model selection is finished, evaluate the chosen model on the untouched test set.

Record:

- MAE = ______ MPa
- RMSE = ______ MPa
- R² = ______

### Engineering Interpretation

Write 3–5 sentences explaining:

- what the error means physically;
- whether the model appears useful;
- whether the test error is acceptable relative to the target range.

---

## Part 7 — Residual Analysis

Create:

```matlab
residuals = ytest - ypredTest;
```

Plot residuals vs predicted strength.

Then identify the largest absolute error.

Record:

- Actual strength = ______ MPa
- Predicted strength = ______ MPa
- Residual = ______ MPa
- Absolute error = ______ MPa

### Questions

1. Was the largest-error observation overpredicted or underpredicted?
2. Why is this observation important even if average RMSE is acceptable?

---

## Part 8 — Feature Importance

Use:

```matlab
importance = predictorImportance(finalModel);
```

List the top three features.

1. __________________
2. __________________
3. __________________

### Discussion

Do these variables make physical sense for concrete strength?

Why does feature importance not prove causation?

---

## Part 9 — Data Leakage Debugging

The following code is incorrect:

```matlab
mu = mean([Xdev;Xtest],1);
sigma = std([Xdev;Xtest],0,1);

XdevScaled = (Xdev-mu)./sigma;
XtestScaled = (Xtest-mu)./sigma;
```

### Tasks

1. Explain the data leakage.
2. Rewrite the code so that scaling parameters come from development data only.

---

## Part 10 — Engineering Project Summary

Write a short 5–8 sentence summary including:

- engineering objective;
- dataset and target;
- model candidates;
- cross-validation method;
- selected model;
- final test performance;
- one failure case;
- one limitation;
- one future improvement.

---

## Exit Ticket

Answer before leaving class.

1. Why should the final test set be used only after model selection?
2. What is the purpose of cross-validation?
3. Give one example of a hyperparameter.
4. What is the difference between training performance and generalization?
5. Why should an engineer inspect individual large errors?

---

## Classwork Checkoff

Before class ends, confirm that you completed:

- [ ] candidate-model comparison;
- [ ] 5-fold cross-validation;
- [ ] tree hyperparameter tuning;
- [ ] overfitting/underfitting plot;
- [ ] 5-fold vs 10-fold comparison;
- [ ] final test MAE, RMSE, and R²;
- [ ] residual plot;
- [ ] largest-error analysis;
- [ ] feature-importance interpretation;
- [ ] data-leakage correction;
- [ ] engineering summary.

---

## Laboratory Submission

The completed Week 12 classwork is a required laboratory submission.

### Submit Through Brightspace

Submit **one MATLAB file** containing all required code, results, figures, and written responses.

Accepted formats:

- `.m`
- `.mlx`

### Required File Name

```text
LastName_FirstName_ESC113_Week12_Lab.m
```

or:

```text
LastName_FirstName_ESC113_Week12_Lab.mlx
```

### Submission Checklist

Your submitted file must include:

- [ ] your name at the top of the file;
- [ ] candidate-model comparison;
- [ ] 5-fold cross-validation;
- [ ] tree hyperparameter tuning;
- [ ] training vs cross-validated RMSE plot;
- [ ] 5-fold vs 10-fold cross-validation comparison;
- [ ] final test MAE, RMSE, and R²;
- [ ] actual-vs-predicted plot;
- [ ] residual plot;
- [ ] largest-error analysis;
- [ ] feature-importance interpretation;
- [ ] corrected data-leakage code;
- [ ] engineering summary;
- [ ] exit-ticket answers.

The file must run without errors. All plots must include descriptive titles, axis labels, and engineering units where applicable.

## Required Toolbox

Statistics and Machine Learning Toolbox.
