
%% CAPSTONE PROJECT 1
% Optimizing Delivery Routes for a Food Delivery Service
% Stage 1: Data Acquisition and Preprocessing
% Location: Nairobi, Kenya
% Dataset: Illustrative/simulated delivery data

clc;
clear;
close all;

%% 1. Create output directory

if ~exist('../data', 'dir')
    mkdir('../data');
end

%% 2. Define restaurant depot

Depot = table( ...
    "Restaurant Depot", ...
    -1.2864, ...
    36.8172, ...
    'VariableNames', ...
    {'Location', 'Latitude', 'Longitude'});

%% 3. Generate customer delivery dataset

CustomerID = (1:10)';

Location = [
    "Westlands"
    "Parklands"
    "Kilimani"
    "Lavington"
    "Upper Hill"
    "South B"
    "Eastleigh"
    "Karen"
    "Kasarani"
    "Embakasi"
];

Latitude = [
    -1.2676
    -1.2615
    -1.2921
    -1.2765
    -1.3007
    -1.3133
    -1.2795
    -1.3197
    -1.2220
    -1.3192
];

Longitude = [
    36.8108
    36.8190
    36.7875
    36.7665
    36.8100
    36.8460
    36.8500
    36.7073
    36.8970
    36.9000
];

PreparationTime = [
    8; 10; 7; 12; 9;
    8; 11; 15; 10; 13
];

DeliveryPriority = [
    2; 1; 2; 3; 1;
    2; 3; 1; 2; 3
];

TrafficCategory = [
    "Moderate"
    "High"
    "High"
    "Moderate"
    "High"
    "Moderate"
    "High"
    "Low"
    "Moderate"
    "High"
];

%% 4. Combine variables into a MATLAB table

DeliveryData = table( ...
    CustomerID, Location, Latitude, Longitude, ...
    PreparationTime, DeliveryPriority, TrafficCategory);

%% 5. Inspect the original dataset

disp('ORIGINAL DELIVERY DATASET');
disp(DeliveryData);

%% 6. Data preprocessing

% Remove duplicate customer records
DeliveryData = unique(DeliveryData, 'rows', 'stable');

% Replace missing numerical values with column medians
DeliveryData.Latitude = fillmissing( ...
    DeliveryData.Latitude, 'constant', median(DeliveryData.Latitude));

DeliveryData.Longitude = fillmissing( ...
    DeliveryData.Longitude, 'constant', median(DeliveryData.Longitude));

DeliveryData.PreparationTime = fillmissing( ...
    DeliveryData.PreparationTime, 'constant', ...
    median(DeliveryData.PreparationTime));

% Replace missing categorical values
DeliveryData.Location = fillmissing( ...
    DeliveryData.Location, 'constant', "Unknown");

DeliveryData.TrafficCategory = fillmissing( ...
    DeliveryData.TrafficCategory, 'constant', "Moderate");

%% 7. Validate geographical coordinates

validCoordinates = ...
    DeliveryData.Latitude >= -1.45 & ...
    DeliveryData.Latitude <= -1.15 & ...
    DeliveryData.Longitude >= 36.60 & ...
    DeliveryData.Longitude <= 37.05;

if any(~validCoordinates)
    error('Invalid delivery coordinates detected.');
end

%% 8. Validate preparation times

if any(DeliveryData.PreparationTime < 0)
    error('Preparation times cannot be negative.');
end

%% 9. Display cleaned dataset

disp('CLEANED DELIVERY DATASET');
disp(DeliveryData);

%% 10. Save datasets as CSV files

writetable(DeliveryData, '../data/delivery_data.csv');
writetable(Depot, '../data/depot_data.csv');

%% 11. Display summary statistics

fprintf('\nDATASET SUMMARY\n');

fprintf('Number of delivery customers: %d\n', ...
    height(DeliveryData));

fprintf('Average preparation time: %.2f minutes\n', ...
    mean(DeliveryData.PreparationTime));

fprintf('Maximum preparation time: %.2f minutes\n', ...
    max(DeliveryData.PreparationTime));

fprintf('Minimum preparation time: %.2f minutes\n', ...
    min(DeliveryData.PreparationTime));

fprintf('\nData preprocessing completed successfully.\n');
