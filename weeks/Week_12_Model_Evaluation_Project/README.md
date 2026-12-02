# Week 12 — Model Evaluation, Tuning, and Engineering ML Project

## Primary Environment

**MATLAB Live Editor** with Statistics and Machine Learning Toolbox.

## Topics

- training, validation, and test data
- cross-validation
- hyperparameters
- model selection
- overfitting and underfitting
- reproducibility
- final test evaluation
- engineering reporting

## Primary Lecture Material

- [10-Minute Instructor Lecture](Week_12_10_Minute_Instructor_Lecture.md)
- [Detailed MATLAB Live Editor Class File](Week_12_Live_Editor_Classwork.m)
- [MATLAB Live Editor–Style Lecture](MATLAB_Companion.md)
- [Week 12 Student Classwork Guide](Classwork_Week_12.md)

The **Detailed MATLAB Live Editor Class File** is the primary runnable lesson. It is organized into small `%%` sections with explanation, code, outputs, interpretation prompts, guided classwork, and an exit ticket. Students should run one section at a time in MATLAB Live Editor.

## In-Class Workflow

1. Reserve the final test set.
2. Fit and cross-validate candidate models.
3. Compare linear, tree, and ensemble models.
4. Tune tree complexity using development data only.
5. Compare training and cross-validated error.
6. Evaluate the selected model once on the final test set.
7. Inspect residuals and large errors.
8. Interpret feature importance.
9. Diagnose a data-leakage example.
10. Complete the engineering summary and exit ticket.

## Project Workflow

1. Define the engineering problem.
2. Load and inspect data in MATLAB.
3. Clean and preprocess.
4. Reserve the final test set.
5. Compare models using training/cross-validation data.
6. Tune the selected model.
7. Evaluate once on the test set.
8. Visualize errors.
9. Interpret engineering meaning and limitations.

## Required Week 12 Laboratory Submission

After completing the lecture and classwork, students must submit their Week 12 laboratory work through **Brightspace**.

### Required Submission

Submit **one completed MATLAB file**:

- MATLAB Live Script (`.mlx`), or
- MATLAB script (`.m`).

The file must contain:

1. candidate-model comparison;
2. 5-fold cross-validation results;
3. tree hyperparameter tuning;
4. training vs cross-validated RMSE plot;
5. 5-fold vs 10-fold CV comparison;
6. final-test MAE, RMSE, and R²;
7. actual-vs-predicted plot;
8. residual analysis and largest-error identification;
9. feature-importance results and interpretation;
10. corrected data-leakage workflow;
11. engineering summary and exit-ticket responses.

### File Naming

```text
LastName_FirstName_ESC113_Week12_Lab.m
```

or:

```text
LastName_FirstName_ESC113_Week12_Lab.mlx
```

The submitted file must run without errors and must include the student's name.

## Engineering ML Project Submission

For the larger engineering ML project, students should submit:

- MATLAB Live Script (`.mlx`) or MATLAB script (`.m`);
- project report;
- README;
- data or data-access instructions;
- GitHub repository URL.

Suggested project: **Concrete Compressive Strength Prediction**.

MATLAB Online: https://matlab.mathworks.com/
