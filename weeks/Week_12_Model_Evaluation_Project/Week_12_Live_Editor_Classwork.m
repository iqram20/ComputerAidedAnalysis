%% Week 12 - Model Evaluation, Tuning, and Engineering ML Project
% ESC 113: Computer Aided Analysis for Engineering
% Instructor: Iqram Hussain, PhD
%
% PRIMARY ENVIRONMENT: MATLAB Live Editor
% Required toolbox: Statistics and Machine Learning Toolbox
%
% HOW TO USE THIS FILE
% --------------------
% Open this file in MATLAB or MATLAB Online.
% Run ONE %% section at a time.
%
% For each section:
%   1. Read the explanation.
%   2. Predict what the code will do.
%   3. Run the section.
%   4. Inspect the output, table, or figure.
%   5. Answer the interpretation question before moving on.
%
% WEEK 12 MAIN IDEA
% -----------------
% The final test set is NOT a model-selection tool.
%
% Correct workflow:
%
%   Complete dataset
%          |
%          v
%   Reserve FINAL TEST SET
%          |
%          v
%   Development / training data
%          |
%          v
%   Cross-validation
%          |
%          v
%   Compare candidate models
%          |
%          v
%   Tune hyperparameters
%          |
%          v
%   Choose ONE final model
%          |
%          v
%   Evaluate ONCE on final test data
%
% The central goal is GENERALIZATION: performance on unseen engineering
% conditions, not performance on the data used to fit the model.

clear
clc
close all
rng(42)

%% 1. Engineering Problem
% We will predict concrete compressive strength (MPa).
%
% Each row represents one concrete mixture.
%
% INPUT FEATURES:
%   Cement_kg_m3
%   Water_kg_m3
%   Superplasticizer_kg_m3
%   CoarseAggregate_kg_m3
%   FineAggregate_kg_m3
%   Age_days
%
% TARGET:
%   Strength_MPa
%
% Engineering question:
% Can a machine-learning model estimate compressive strength from mixture
% composition and curing age, while still performing well on unseen data?

fprintf('\nWEEK 12 ENGINEERING QUESTION\n');
fprintf('Predict concrete compressive strength from mixture and curing variables.\n');

%% 2. Create a Self-Contained Engineering Dataset
% The data are included directly so the class file runs without downloading
% an external dataset.
%
% The values preserve realistic trends:
%   - more cement generally increases strength,
%   - more curing time generally increases strength,
%   - excessive water generally reduces strength.
%
% These data are for teaching model-evaluation workflow, not for design use.

Cement_kg_m3 = [250 280 300 320 350 380 400 420 450 470 500 520 ...
                 270 310 340 370 410 440 480 510 260 290 330 360 ...
                 390 430 460 490 530 550 285 315 345 375 405 435 ...
                 465 495 525 545 295 325 355 385 415 445 475 505]';

Water_kg_m3 = [195 190 185 180 175 170 165 160 155 150 145 140 ...
                200 192 184 176 168 162 154 148 205 198 188 181 ...
                173 166 158 151 143 138 196 189 182 174 167 159 ...
                152 146 141 136 194 186 179 171 164 157 149 144]';

Superplasticizer_kg_m3 = [0 0 2 4 6 8 10 12 14 16 18 20 ...
                           0 1 3 5 7 9 11 13 0 0 2 4 ...
                           6 8 10 12 15 18 1 2 3 5 7 9 ...
                           11 13 16 19 1 3 5 7 9 11 14 17]';

CoarseAggregate_kg_m3 = [1050 1040 1035 1025 1015 1005 995 985 975 965 955 945 ...
                          1060 1045 1030 1018 1002 990 978 962 1070 1055 1040 1028 ...
                          1012 998 982 970 952 940 1050 1038 1025 1010 997 984 ...
                          968 954 942 935 1048 1034 1020 1008 994 980 966 950]';

FineAggregate_kg_m3 = [720 730 735 745 755 765 775 785 795 805 815 825 ...
                        710 725 740 750 760 772 788 800 700 715 728 742 ...
                        756 770 786 798 812 828 718 732 746 758 774 790 ...
                        804 818 832 838 722 736 750 764 778 792 806 820]';

Age_days = [3 7 14 28 28 56 56 90 90 180 180 365 ...
             3 7 14 28 56 90 180 365 3 7 14 28 ...
             56 90 180 365 180 365 7 14 28 56 90 180 ...
             365 365 180 365 7 14 28 56 90 180 365 365]';

Strength_MPa = [14 19 24 31 37 43 48 53 58 62 67 72 ...
                13 18 25 33 41 49 58 66 12 17 23 30 ...
                39 47 55 64 69 74 20 26 34 42 50 59 ...
                66 70 71 76 21 27 35 44 52 60 68 73]';

T = table(Cement_kg_m3,Water_kg_m3,Superplasticizer_kg_m3, ...
    CoarseAggregate_kg_m3,FineAggregate_kg_m3,Age_days,Strength_MPa);

disp(head(T))
fprintf('Number of observations = %d\n',height(T));

%% 3. Inspect the Dataset Before Modeling
% Never start model fitting before understanding the data.
%
% Check:
%   - number of rows,
%   - variable names,
%   - missing values,
%   - ranges,
%   - units,
%   - impossible measurements.

disp(T.Properties.VariableNames)

missingCount = sum(ismissing(T));
disp(array2table(missingCount, ...
    'VariableNames',T.Properties.VariableNames))

summary(T)

% CLASS DISCUSSION:
% Why should an engineer inspect the dataset before train/test splitting?

%% 4. Define Features X and Target y
% X contains predictor variables.
% y contains the continuous quantity we want to predict.

featureNames = {'Cement_kg_m3','Water_kg_m3', ...
    'Superplasticizer_kg_m3','CoarseAggregate_kg_m3', ...
    'FineAggregate_kg_m3','Age_days'};

X = T{:,featureNames};
y = T.Strength_MPa;

fprintf('X dimensions = %d rows x %d features\n',size(X,1),size(X,2));
fprintf('y dimensions = %d rows x %d column\n',size(y,1),size(y,2));

%% 5. Visualize Important Relationships
% Before fitting models, look for basic engineering relationships.

figure
scatter(T.Cement_kg_m3,T.Strength_MPa,55,T.Age_days,'filled')
xlabel('Cement (kg/m^3)')
ylabel('Compressive Strength (MPa)')
title('Strength vs Cement Content')
cb = colorbar;
cb.Label.String = 'Age (days)';
grid on

figure
scatter(T.Water_kg_m3,T.Strength_MPa,55,T.Age_days,'filled')
xlabel('Water (kg/m^3)')
ylabel('Compressive Strength (MPa)')
title('Strength vs Water Content')
cb = colorbar;
cb.Label.String = 'Age (days)';
grid on

% INTERPRETATION:
% Look for direction, nonlinearity, clusters, and possible interactions.

%% 6. Reserve the FINAL Test Set
% This is the most important Week 12 workflow step.
%
% We reserve 20%% of the data as a final test set.
%
% The final test set must NOT be used for:
%   - choosing between candidate models,
%   - tuning MaxNumSplits,
%   - choosing NumLearningCycles,
%   - calculating preprocessing parameters.
%
% We will use only development data for model selection.

rng(42)
cvHoldout = cvpartition(length(y),'HoldOut',0.20);

devIdx = training(cvHoldout);
testIdx = test(cvHoldout);

Xdev = X(devIdx,:);
ydev = y(devIdx);

Xtest = X(testIdx,:);
ytest = y(testIdx);

fprintf('Development observations = %d\n',length(ydev));
fprintf('Final test observations = %d\n',length(ytest));

%% 7. Why Cross-Validation?
% If we use only one development split, model comparison may depend strongly
% on which observations happen to fall in that split.
%
% K-fold cross-validation:
%
%   Development data
%         |
%         v
%   Fold 1: validate here, train on the other folds
%   Fold 2: validate here, train on the other folds
%   ...
%   Fold K
%
% Each development observation receives an out-of-fold prediction.
%
% IMPORTANT:
% The final test set is still untouched.

%% 8. Candidate Model 1 - Linear Regression
% A linear model provides a useful interpretable baseline.
%
% IMPORTANT MATLAB NOTE:
% fitlm returns a LinearModel object. Instead of calling crossval directly
% on that object, we perform 5-fold cross-validation explicitly.
%
% This also makes the workflow easier to understand:
%   1. create five folds;
%   2. fit on four folds;
%   3. predict the held-out fold;
%   4. repeat until every development observation has an out-of-fold
%      prediction.

rng(42)
cvLinear = cvpartition(length(ydev),'KFold',5);

predLinearCV = zeros(size(ydev));

for fold = 1:cvLinear.NumTestSets

    foldTrainIdx = training(cvLinear,fold);
    foldValIdx = test(cvLinear,fold);

    XfoldTrain = Xdev(foldTrainIdx,:);
    yfoldTrain = ydev(foldTrainIdx);

    XfoldVal = Xdev(foldValIdx,:);

    foldModel = fitlm(XfoldTrain,yfoldTrain);

    predLinearCV(foldValIdx) = predict(foldModel,XfoldVal);
end

rmseLinearCV = sqrt(mean((ydev-predLinearCV).^2));
maeLinearCV = mean(abs(ydev-predLinearCV));

fprintf('Linear model 5-fold CV MAE  = %.2f MPa\n',maeLinearCV);
fprintf('Linear model 5-fold CV RMSE = %.2f MPa\n',rmseLinearCV);

% After cross-validation, fit one linear model on all development data.
% This object is useful later if you want to inspect coefficients.
linearModel = fitlm(Xdev,ydev);

%% 9. Candidate Model 2 - Regression Tree
% A regression tree can represent nonlinear relationships and interactions.
%
% The tree has a hyperparameter:
%   MaxNumSplits
%
% Here we start with a moderate setting.

treeModel = fitrtree(Xdev,ydev, ...
    'PredictorNames',featureNames, ...
    'MaxNumSplits',8);

cvTree = crossval(treeModel,'KFold',5);
predTreeCV = kfoldPredict(cvTree);

rmseTreeCV = sqrt(mean((ydev-predTreeCV).^2));
maeTreeCV = mean(abs(ydev-predTreeCV));

fprintf('Tree model 5-fold CV MAE  = %.2f MPa\n',maeTreeCV);
fprintf('Tree model 5-fold CV RMSE = %.2f MPa\n',rmseTreeCV);

%% 10. Candidate Model 3 - Bagged Tree Ensemble
% A bagged ensemble combines predictions from many trees.
%
% Bagging can reduce the instability of a single tree.

ensembleModel = fitrensemble(Xdev,ydev, ...
    'Method','Bag', ...
    'NumLearningCycles',100, ...
    'Learners',templateTree('MaxNumSplits',10), ...
    'PredictorNames',featureNames);

cvEnsemble = crossval(ensembleModel,'KFold',5);
predEnsembleCV = kfoldPredict(cvEnsemble);

rmseEnsembleCV = sqrt(mean((ydev-predEnsembleCV).^2));
maeEnsembleCV = mean(abs(ydev-predEnsembleCV));

fprintf('Ensemble 5-fold CV MAE  = %.2f MPa\n',maeEnsembleCV);
fprintf('Ensemble 5-fold CV RMSE = %.2f MPa\n',rmseEnsembleCV);

%% 11. Compare Candidate Models Using Development Data Only
% Model comparison belongs in the development stage.
%
% We have still NOT used the final test set.

Model = ["Linear Regression";"Regression Tree";"Bagged Ensemble"];
CV_MAE_MPa = [maeLinearCV;maeTreeCV;maeEnsembleCV];
CV_RMSE_MPa = [rmseLinearCV;rmseTreeCV;rmseEnsembleCV];

comparison = table(Model,CV_MAE_MPa,CV_RMSE_MPa);
comparison = sortrows(comparison,'CV_RMSE_MPa');

disp(comparison)

% CLASS DISCUSSION:
% Is the model with the smallest CV RMSE automatically the best engineering
% choice? What other factors should be considered?

%% 12. Hyperparameter Tuning - Tree Complexity
% We now tune MaxNumSplits.
%
% IMPORTANT:
% Every candidate is evaluated using cross-validation on DEVELOPMENT data.
% The final test set remains untouched.

splitValues = [2 4 6 8 12 16 24];

treeCV_RMSE = zeros(length(splitValues),1);
treeCV_MAE = zeros(length(splitValues),1);

for i = 1:length(splitValues)

    candidateTree = fitrtree(Xdev,ydev, ...
        'PredictorNames',featureNames, ...
        'MaxNumSplits',splitValues(i));

    cvCandidate = crossval(candidateTree,'KFold',5);
    predCandidate = kfoldPredict(cvCandidate);

    treeCV_RMSE(i) = sqrt(mean((ydev-predCandidate).^2));
    treeCV_MAE(i) = mean(abs(ydev-predCandidate));
end

tuningTable = table(splitValues',treeCV_MAE,treeCV_RMSE, ...
    'VariableNames',{'MaxNumSplits','CV_MAE_MPa','CV_RMSE_MPa'});

disp(tuningTable)

%% 13. Visualize the Tuning Curve
% A tuning curve helps us see whether increasing complexity improves
% cross-validated performance.

figure
plot(splitValues,treeCV_RMSE,'o-','LineWidth',1.6)
xlabel('Maximum Number of Splits')
ylabel('5-Fold CV RMSE (MPa)')
title('Tree Hyperparameter Tuning')
grid on

[bestTreeRMSE,bestIdx] = min(treeCV_RMSE);
bestMaxSplits = splitValues(bestIdx);

fprintf('Best MaxNumSplits = %d\n',bestMaxSplits);
fprintf('Best tree CV RMSE = %.2f MPa\n',bestTreeRMSE);

%% 14. Overfitting vs Underfitting
% UNDERFITTING:
%   model too simple
%   training/development performance is poor
%
% OVERFITTING:
%   model fits development data too specifically
%   training error becomes very small
%   unseen-data performance does not improve or becomes worse
%
% We compare training RMSE and cross-validated RMSE for several tree sizes.

trainRMSE = zeros(length(splitValues),1);

for i = 1:length(splitValues)

    m = fitrtree(Xdev,ydev, ...
        'PredictorNames',featureNames, ...
        'MaxNumSplits',splitValues(i));

    predTrain = predict(m,Xdev);
    trainRMSE(i) = sqrt(mean((ydev-predTrain).^2));
end

figure
plot(splitValues,trainRMSE,'o-','LineWidth',1.6)
hold on
plot(splitValues,treeCV_RMSE,'s-','LineWidth',1.6)
hold off
xlabel('Maximum Number of Splits')
ylabel('RMSE (MPa)')
title('Training Error vs Cross-Validated Error')
legend('Training RMSE','Cross-Validated RMSE','Location','best')
grid on

% INTERPRETATION:
% Training error usually decreases as a model becomes more flexible.
% Cross-validated error is more useful for estimating generalization.

%% 15. Fit the Selected Final Model
% Assume we select the tuned regression tree after considering:
%   - CV performance,
%   - interpretability,
%   - computational cost,
%   - engineering plausibility.
%
% We now fit ONE final model on ALL development data.

finalModel = fitrtree(Xdev,ydev, ...
    'PredictorNames',featureNames, ...
    'MaxNumSplits',bestMaxSplits);

%% 16. FINAL TEST EVALUATION - Use the Test Set Once
% Only now do we use Xtest and ytest.
%
% This result estimates how the selected model performs on unseen data.

ypredTest = predict(finalModel,Xtest);

testMAE = mean(abs(ytest-ypredTest));
testRMSE = sqrt(mean((ytest-ypredTest).^2));

SSres = sum((ytest-ypredTest).^2);
SStot = sum((ytest-mean(ytest)).^2);
testR2 = 1 - SSres/SStot;

fprintf('\nFINAL TEST RESULTS\n');
fprintf('MAE  = %.2f MPa\n',testMAE);
fprintf('RMSE = %.2f MPa\n',testRMSE);
fprintf('R^2  = %.3f\n',testR2);

%% 17. Actual vs Predicted Plot
% Points close to the diagonal represent accurate predictions.

figure
scatter(ytest,ypredTest,65,'filled')
hold on

lims = [min([ytest;ypredTest])-3 max([ytest;ypredTest])+3];
plot(lims,lims,'--','LineWidth',1.4)

hold off
xlabel('Actual Strength (MPa)')
ylabel('Predicted Strength (MPa)')
title('Final Test Set: Actual vs Predicted')
grid on
axis equal
xlim(lims)
ylim(lims)

%% 18. Residual Analysis
% Residual = Actual - Predicted
%
% Positive residual:
%   actual > predicted
%   model underpredicted
%
% Negative residual:
%   actual < predicted
%   model overpredicted
%
% Randomly scattered residuals around zero are generally preferable to a
% strong systematic pattern.

residuals = ytest - ypredTest;

figure
scatter(ypredTest,residuals,65,'filled')
yline(0,'--','LineWidth',1.3)
xlabel('Predicted Strength (MPa)')
ylabel('Residual: Actual - Predicted (MPa)')
title('Residuals vs Predicted Strength')
grid on

%% 19. Inspect the Largest Errors
% Average metrics can hide individual failure cases.
%
% Engineers should inspect the largest errors and ask:
%   - Are these unusual mixtures?
%   - Are they outside the dominant data range?
%   - Are important predictors missing?
%   - Would this error matter in practice?

absoluteError = abs(residuals);
[sortedError,order] = sort(absoluteError,'descend');

errorTable = table( ...
    ytest(order), ...
    ypredTest(order), ...
    residuals(order), ...
    sortedError, ...
    'VariableNames',{'Actual_MPa','Predicted_MPa', ...
    'Residual_MPa','AbsoluteError_MPa'});

disp(errorTable)

%% 20. Feature Importance
% Feature importance can help describe which predictors the tree used most.
%
% IMPORTANT:
% Predictor importance does NOT prove causation.

importance = predictorImportance(finalModel);

importanceTable = table(string(featureNames)',importance', ...
    'VariableNames',{'Feature','Importance'});

importanceTable = sortrows(importanceTable,'Importance','descend');
disp(importanceTable)

figure
bar(categorical(importanceTable.Feature),importanceTable.Importance)
ylabel('Predictor Importance')
title('Final Tree: Feature Importance')
grid on

%% 21. Reproducibility Checklist
% A reproducible engineering ML project should report:
%
% [ ] Engineering question
% [ ] Dataset source
% [ ] Meaning of one row
% [ ] Feature names and units
% [ ] Target definition and units
% [ ] Missing-data handling
% [ ] Random seed
% [ ] Test-set reservation method
% [ ] Cross-validation method
% [ ] Hyperparameters evaluated
% [ ] Model-selection criterion
% [ ] Final test metrics
% [ ] Error/failure-case analysis
% [ ] Limitations
% [ ] Software and toolbox requirements
%
% Reproducibility means another person should be able to understand and
% repeat the workflow.

%% 22. Engineering Interpretation
% A machine-learning result is not complete when MATLAB prints RMSE.
%
% A strong interpretation should answer:
%
% 1. What engineering quantity was predicted?
% 2. What was the final unseen-data error?
% 3. Is that error small or large relative to the target range?
% 4. Where did the model fail?
% 5. Which variables were influential?
% 6. Are those influences physically plausible?
% 7. What important variables may be missing?
% 8. Would this model be acceptable for screening, estimation, or design?
%
% Never claim that predictive association automatically proves causation.

%% 23. CLASSWORK 1 - Identify Data Roles
% Work with a partner.
%
% Answer in comments below.
%
% A. Which data are used to FIT candidate models?
% B. Which data are used to SELECT models/hyperparameters?
% C. Which data are used only for FINAL evaluation?
% D. Why is repeatedly checking the final test set a problem?
%
% STUDENT ANSWERS:
% A.
% B.
% C.
% D.

%% 24. CLASSWORK 2 - Compare Three Models
% Use the comparison table created earlier.
%
% Tasks:
% 1. Identify the model with the lowest CV RMSE.
% 2. Identify the model that is easiest to interpret.
% 3. Explain whether the same model wins both criteria.
% 4. State which model YOU would choose and why.
%
% STUDENT ANSWER:
%

%% 25. CLASSWORK 3 - Tune a Tree
% Change the candidate split values to:
%
%   [2 3 5 10 15 20 30]
%
% Re-run the tuning code.
%
% Record:
%   best MaxNumSplits =
%   best CV RMSE =
%
% Then answer:
% Did a larger tree always improve cross-validated performance?
%
% STUDENT ANSWER:
%

%% 26. CLASSWORK 4 - Compare 5-Fold vs 10-Fold CV
% For the final selected tree architecture:
%
% 1. Create a 5-fold CV model.
% 2. Create a 10-fold CV model.
% 3. Calculate RMSE for each.
% 4. Compare the values.
%
% Starter code:
%
% modelForCV = fitrtree(Xdev,ydev, ...
%     'PredictorNames',featureNames, ...
%     'MaxNumSplits',bestMaxSplits);
%
% cv5 = crossval(modelForCV,'KFold',5);
% pred5 = kfoldPredict(cv5);
%
% YOUR CODE FOR 10-FOLD CV:
%

%% 27. CLASSWORK 5 - Residual Interpretation
% From errorTable:
%
% 1. Find the observation with the largest absolute test error.
% 2. Was it overpredicted or underpredicted?
% 3. How large was the error in MPa?
% 4. Why is inspecting this case useful?
%
% STUDENT ANSWER:
%

%% 28. CLASSWORK 6 - Feature Importance
% Using importanceTable:
%
% 1. Identify the top three features.
% 2. Explain whether their ranking is physically plausible.
% 3. Does high feature importance prove causation?
%
% STUDENT ANSWER:
%

%% 29. CLASSWORK 7 - Data Leakage Debugging
% Consider this INCORRECT workflow:
%
% mu = mean([Xdev;Xtest],1);
% sigma = std([Xdev;Xtest],0,1);
% XdevScaled = (Xdev-mu)./sigma;
% XtestScaled = (Xtest-mu)./sigma;
%
% Questions:
% 1. What is wrong?
% 2. Which dataset contaminated model development?
% 3. Rewrite the workflow correctly using development statistics only.
%
% YOUR CORRECTED CODE:
%

%% 30. CLASSWORK 8 - Final Engineering Summary
% Write 5-8 sentences in comments.
%
% Include:
%   - engineering objective,
%   - selected model,
%   - model-selection method,
%   - final test MAE/RMSE/R^2,
%   - one failure mode,
%   - one limitation,
%   - one recommendation for future improvement.
%
% STUDENT SUMMARY:
%

%% 31. EXIT TICKET
% Before leaving class, answer these four questions:
%
% 1. Why should the final test set be used only once?
%
% 2. What is the purpose of cross-validation?
%
% 3. What is one hyperparameter from this lesson?
%
% 4. What is the difference between good training performance and good
%    generalization?
%
% ANSWERS:
% 1.
% 2.
% 3.
% 4.

%% 32. Optional Challenge - Automatic Hyperparameter Optimization
% MATLAB can also perform automatic hyperparameter optimization.
%
% IMPORTANT:
% Run optimization only on DEVELOPMENT data, never on the final test set.
%
% Uncomment to try:
%
% tunedEnsemble = fitrensemble( ...
%     Xdev,ydev, ...
%     'OptimizeHyperparameters','auto', ...
%     'HyperparameterOptimizationOptions', ...
%     struct('ShowPlots',true,'Verbose',1));
%
% Then, only AFTER optimization is complete:
%
% tunedPred = predict(tunedEnsemble,Xtest);
% tunedRMSE = sqrt(mean((ytest-tunedPred).^2));
%
% Compare the tuned ensemble with the simpler selected model.
%
% Ask:
% Is a small performance improvement worth the added complexity?

%% 33. Week 12 Take-Home Message
%
% MODEL DEVELOPMENT:
%   fit + cross-validation + tuning
%
% FINAL EVALUATION:
%   untouched test set
%
% ENGINEERING JUDGMENT:
%   metrics + plots + failure cases + physical plausibility + limitations
%
% A good model is not the one that memorizes the training data.
% A good model is one that GENERALIZES to unseen engineering conditions.
