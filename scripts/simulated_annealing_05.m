
%% CAPSTONE PROJECT 1
% Stage 5: Simulated Annealing Optimization
% Comparison of NN, GA and SA algorithms

clc;
clear;
close all;

%% 1. Locate project folders

scriptFolder = fileparts(mfilename('fullpath'));
projectFolder = fileparts(scriptFolder);

dataFolder = fullfile(projectFolder, 'data');
resultsFolder = fullfile(projectFolder, 'results');

%% 2. Load existing optimization results

load(fullfile(resultsFolder, 'optimized_routes.mat'));

TimeTable = readtable( ...
    fullfile(dataFolder, 'travel_time_matrix.csv'));

TravelTimeMatrix = table2array(TimeTable(:, 2:end));

NumberOfLocations = size(TravelTimeMatrix, 1);

Depot = 1;
Customers = 2:NumberOfLocations;

NumberOfCustomers = length(Customers);

%% 3. Define route cost function

routeCost = @(route) sum( ...
    TravelTimeMatrix(sub2ind( ...
    size(TravelTimeMatrix), ...
    route(1:end-1), route(2:end))));

%% 4. Simulated Annealing parameters

rng(456);

InitialTemperature = 10;
CoolingRate = 0.9995;
MaximumIterations = 15000;

Temperature = InitialTemperature;

%% 5. Generate initial route

% Start with a random customer sequence

CurrentRoute = [Depot, Customers(randperm(NumberOfCustomers)), Depot];

CurrentCost = routeCost(CurrentRoute);

BestSARoute = CurrentRoute;
BestSACost = CurrentCost;

% Store best cost at each iteration
BestCostHistory = zeros(MaximumIterations, 1);

%% 6. Simulated Annealing optimization

for iteration = 1:MaximumIterations

    % Create a neighbouring route by swapping two customers

    NewRoute = CurrentRoute;

    SwapPositions = randperm(NumberOfCustomers, 2);

    RoutePositions = SwapPositions + 1;

    NewRoute(RoutePositions) = ...
        NewRoute(fliplr(RoutePositions));

    % Calculate new route cost

    NewCost = routeCost(NewRoute);

    % Calculate change in cost

    Delta = NewCost - CurrentCost;

    % Accept better routes automatically.
    % Sometimes accept worse routes to escape local optima.

    if Delta < 0 || rand < exp(-Delta / Temperature)

        CurrentRoute = NewRoute;

        CurrentCost = NewCost;

    end

    % Update best route found

    if CurrentCost < BestSACost

        BestSACost = CurrentCost;

        BestSARoute = CurrentRoute;

    end

    % Reduce temperature gradually

    Temperature = Temperature * CoolingRate;

    BestCostHistory(iteration) = BestSACost;

end

%% 7. Compare all three algorithms

fprintf('\nSIMULATED ANNEALING RESULTS\n');

fprintf('Best route: ');

disp(BestSARoute);

fprintf('Estimated travel time: %.2f minutes\n', ...
    BestSACost);

fprintf('\nTHREE-ALGORITHM COMPARISON\n');

Algorithm = [
    "Nearest Neighbor"
    "Genetic Algorithm"
    "Simulated Annealing"
];

EstimatedTravelTime = [
    NNTime
    BestTime
    BestSACost
];

ComparisonTable = table( ...
    Algorithm, EstimatedTravelTime);

disp(ComparisonTable);

%% 8. Calculate improvements against Nearest Neighbor

fprintf('\nIMPROVEMENT AGAINST NEAREST NEIGHBOR\n');

fprintf('Genetic Algorithm: %.2f%%\n', ...
    ((NNTime-BestTime)/NNTime)*100);

fprintf('Simulated Annealing: %.2f%%\n', ...
    ((NNTime-BestSACost)/NNTime)*100);

%% 9. Plot convergence of Simulated Annealing

figure('Name', 'Simulated Annealing Convergence');

plot(1:MaximumIterations, BestCostHistory, ...
    'LineWidth', 1.8);

xlabel('Iteration');

ylabel('Best Estimated Travel Time (Minutes)');

title('Simulated Annealing Convergence');

grid on;

saveas(gcf, ...
    fullfile(resultsFolder, 'SA_convergence.png'));

%% 10. Plot comparison of three algorithms

figure('Name', 'Three Algorithm Comparison');

bar(EstimatedTravelTime);

set(gca, 'XTick', 1:3, ...
    'XTickLabel', Algorithm);

ylabel('Estimated Travel Time (Minutes)');

title('Comparison of Three Route Optimization Algorithms');

grid on;

saveas(gcf, ...
    fullfile(resultsFolder, 'three_algorithm_comparison.png'));

%% 11. Save final results

writetable(ComparisonTable, ...
    fullfile(resultsFolder, 'three_algorithm_results.csv'));

save(fullfile(resultsFolder, 'optimized_routes.mat'), ...
    'BestSARoute', 'BestSACost', ...
    'BestCostHistory', '-append');

fprintf('\nStage 5 completed successfully.\n');
