
%% CAPSTONE PROJECT 1
% Stage 6: Final Visualization of Three Optimization Algorithms
% Nearest Neighbor, Genetic Algorithm and Simulated Annealing

clc;
clear;
close all;

%% 1. Locate project folders

scriptFolder = fileparts(mfilename('fullpath'));
projectFolder = fileparts(scriptFolder);

dataFolder = fullfile(projectFolder, 'data');
resultsFolder = fullfile(projectFolder, 'results');
figuresFolder = fullfile(projectFolder, 'figures');

if ~exist(figuresFolder, 'dir')
    mkdir(figuresFolder);
end

%% 2. Load all optimization results

load(fullfile(resultsFolder, 'optimized_routes.mat'));

%% 3. Import geographical coordinates

DeliveryData = readtable( ...
    fullfile(dataFolder, 'delivery_data.csv'));

DepotData = readtable( ...
    fullfile(dataFolder, 'depot_data.csv'));

Latitude = [
    DepotData.Latitude;
    DeliveryData.Latitude
];

Longitude = [
    DepotData.Longitude;
    DeliveryData.Longitude
];

LocationNames = [
    string(DepotData.Location);
    string(DeliveryData.Location)
];

%% 4. Define the three routes

Routes = {
    NNRoute
    BestRoute
    BestSARoute
};

RouteNames = {
    'Nearest Neighbor'
    'Genetic Algorithm'
    'Simulated Annealing'
};

RouteColors = [
    0.00 0.45 0.74
    0.85 0.33 0.10
    0.47 0.67 0.19
];

%% 5. Create three-route visualization

figure('Name', 'Final Route Comparison', ...
    'Position', [100 100 1400 550]);

for k = 1:3

    subplot(1,3,k);

    hold on;
    grid on;

    CurrentRoute = Routes{k};

    % Plot delivery route
    hRoute = plot( ...
        Longitude(CurrentRoute), ...
        Latitude(CurrentRoute), ...
        '-o', ...
        'Color', RouteColors(k,:), ...
        'LineWidth', 2, ...
        'MarkerSize', 5, ...
        'MarkerFaceColor', RouteColors(k,:));

    % Highlight restaurant depot
    hDepot = scatter( ...
        Longitude(1), Latitude(1), ...
        120, 'filled', 's', ...
        'MarkerFaceColor', [0.1 0.1 0.1]);

    % Show customer locations
    hCustomers = scatter( ...
        Longitude(2:end), Latitude(2:end), ...
        45, 'filled', ...
        'MarkerFaceColor', [0.2 0.6 0.9]);

    % Add location labels
    for j = 1:length(LocationNames)

        text( ...
            Longitude(j)+0.001, ...
            Latitude(j)+0.001, ...
            LocationNames(j), ...
            'FontSize', 7);

    end

    title(RouteNames{k});

    xlabel('Longitude');
    ylabel('Latitude');

    legend( ...
        [hRoute, hDepot, hCustomers], ...
        {'Delivery Route', 'Restaurant Depot', ...
        'Customer Locations'}, ...
        'Location', 'best', ...
        'FontSize', 7);

    axis tight;

    hold off;

end

sgtitle('Comparison of Three Delivery Route Optimization Algorithms');

saveas(gcf, ...
    fullfile(figuresFolder, 'three_route_visualization.png'));

%% 6. Create final performance comparison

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

figure('Name', 'Final Algorithm Performance');

bar(EstimatedTravelTime);

set(gca, ...
    'XTick', 1:3, ...
    'XTickLabel', Algorithm);

ylabel('Estimated Travel Time (Minutes)');

title('Final Performance Comparison');

grid on;

saveas(gcf, ...
    fullfile(figuresFolder, 'final_performance_comparison.png'));

%% 7. Display final results

disp('FINAL OPTIMIZATION RESULTS');

disp(ComparisonTable);

fprintf('\nBEST PERFORMING ALGORITHM: GENETIC ALGORITHM\n');

fprintf('Best estimated travel time: %.2f minutes\n', ...
    min(EstimatedTravelTime));

fprintf('\nStage 6 completed successfully.\n');
