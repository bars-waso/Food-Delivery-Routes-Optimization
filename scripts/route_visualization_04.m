
%% CAPSTONE PROJECT 1
% Stage 4: Route Visualization and Performance Comparison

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

%% 2. Load optimization results

load(fullfile(resultsFolder, 'optimized_routes.mat'));

%% 3. Import location coordinates

DeliveryData = readtable( ...
    fullfile(dataFolder, 'delivery_data.csv'));

Depot = readtable( ...
    fullfile(dataFolder, 'depot_data.csv'));

Latitude = [
    Depot.Latitude;
    DeliveryData.Latitude
];

Longitude = [
    Depot.Longitude;
    DeliveryData.Longitude
];

LocationNames = [
    string(Depot.Location);
    string(DeliveryData.Location)
];

%% 4. Create route visualization

figure('Name', 'Delivery Route Optimization', ...
    'Position', [100 100 1200 550]);

% Nearest Neighbor route
subplot(1,2,1);

hold on;
grid on;

for i = 1:length(NNRoute)-1

    plot( ...
        Longitude(NNRoute(i:i+1)), ...
        Latitude(NNRoute(i:i+1)), ...
        '-o', 'LineWidth', 1.8);

end

scatter(Longitude(1), Latitude(1), ...
    120, 'filled', 'MarkerEdgeColor', 'k');

scatter(Longitude(2:end), Latitude(2:end), ...
    55, 'filled', 'MarkerEdgeColor', 'k');

for i = 1:length(LocationNames)

    text(Longitude(i)+0.002, Latitude(i), ...
        LocationNames(i), 'FontSize', 8);

end

title('Nearest Neighbor Route');

xlabel('Longitude');
ylabel('Latitude');

hold off;

% Genetic Algorithm route
subplot(1,2,2);

hold on;
grid on;

for i = 1:length(BestRoute)-1

    plot( ...
        Longitude(BestRoute(i:i+1)), ...
        Latitude(BestRoute(i:i+1)), ...
        '-o', 'LineWidth', 1.8);

end

scatter(Longitude(1), Latitude(1), ...
    120, 'filled', 'MarkerEdgeColor', 'k');

scatter(Longitude(2:end), Latitude(2:end), ...
    55, 'filled', 'MarkerEdgeColor', 'k');

for i = 1:length(LocationNames)

    text(Longitude(i)+0.002, Latitude(i), ...
        LocationNames(i), 'FontSize', 8);

end

title('Genetic Algorithm Optimized Route');

xlabel('Longitude');
ylabel('Latitude');

hold off;

sgtitle('Comparison of Food Delivery Routes - Nairobi');

saveas(gcf, ...
    fullfile(figuresFolder, 'route_comparison.png'));

%% 5. Compare estimated travel times

figure('Name', 'Travel Time Comparison');

bar([NNTime, BestTime]);

set(gca, 'XTickLabel', ...
    {'Nearest Neighbor', 'Genetic Algorithm'});

ylabel('Estimated Travel Time (Minutes)');

title('Comparison of Route Optimization Algorithms');

grid on;

saveas(gcf, ...
    fullfile(figuresFolder, 'travel_time_comparison.png'));

%% 6. Display final comparison

fprintf('\nROUTE OPTIMIZATION SUMMARY\n');

fprintf('Nearest Neighbor: %.2f minutes\n', NNTime);

fprintf('Genetic Algorithm: %.2f minutes\n', BestTime);

fprintf('Time saved: %.2f minutes\n', NNTime-BestTime);

fprintf('Improvement: %.2f percent\n', ...
    ((NNTime-BestTime)/NNTime)*100);

fprintf('\nStage 4 completed successfully.\n');
