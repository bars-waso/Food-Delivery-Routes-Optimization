
%% CAPSTONE PROJECT 1
% Stage 7: Optimization Result Validation

clc;
clear;
close all;

%% 1. Locate project folders

scriptFolder = fileparts(mfilename('fullpath'));
projectFolder = fileparts(scriptFolder);

resultsFolder = fullfile(projectFolder, 'results');
dataFolder = fullfile(projectFolder, 'data');

%% 2. Load saved results

load(fullfile(resultsFolder, 'optimized_routes.mat'));

TimeTable = readtable( ...
    fullfile(dataFolder, 'travel_time_matrix.csv'));

TravelTimeMatrix = table2array(TimeTable(:, 2:end));

NumberOfLocations = size(TravelTimeMatrix, 1);

Depot = 1;
Customers = 2:NumberOfLocations;

%% 3. Collect routes and reported costs

Routes = {
    NNRoute
    BestRoute
    BestSARoute
};

AlgorithmNames = [
    "Nearest Neighbor"
    "Genetic Algorithm"
    "Simulated Annealing"
];

ReportedCosts = [
    NNTime
    BestTime
    BestSACost
];

CalculatedCosts = zeros(3,1);
ValidRoute = false(3,1);

%% 4. Validate each route

for i = 1:3

    CurrentRoute = Routes{i};

    % Check depot at beginning and end
    CorrectDepot = ...
        CurrentRoute(1) == Depot && ...
        CurrentRoute(end) == Depot;

    % Extract customer visits
    VisitedCustomers = CurrentRoute(2:end-1);

    % Check that all customers are visited once
    CorrectCustomers = ...
        isequal(sort(VisitedCustomers), Customers);

    % Recalculate route cost
    CalculatedCosts(i) = sum( ...
        TravelTimeMatrix(sub2ind( ...
        size(TravelTimeMatrix), ...
        CurrentRoute(1:end-1), ...
        CurrentRoute(2:end))));

    % Route is valid only if both conditions hold
    ValidRoute(i) = CorrectDepot && CorrectCustomers;

end

%% 5. Display validation results

ValidationTable = table( ...
    AlgorithmNames, ...
    ValidRoute, ...
    ReportedCosts, ...
    CalculatedCosts, ...
    'VariableNames', ...
    {'Algorithm','ValidRoute','ReportedTime','RecalculatedTime'});

disp('OPTIMIZATION VALIDATION RESULTS');

disp(ValidationTable);

%% 6. Check cost consistency

CostDifference = abs(ReportedCosts - CalculatedCosts);

if any(~ValidRoute)
    error('One or more optimization routes are invalid.');
end

if any(CostDifference > 0.01)
    error('Reported and recalculated route costs do not match.');
end

fprintf('\nAll three routes passed validation.\n');
fprintf('Every customer is visited exactly once.\n');
fprintf('Every route starts and ends at the depot.\n');
fprintf('All route costs were independently recalculated.\n');

%% 7. Save validation results

writetable(ValidationTable, ...
    fullfile(resultsFolder, 'validation_results.csv'));

fprintf('\nStage 7 completed successfully.\n');
