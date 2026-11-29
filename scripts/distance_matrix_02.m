
%% CAPSTONE PROJECT 1
% Optimizing Delivery Routes for a Food Delivery Service
% Stage 2: Distance Matrix and Traffic Integration
% Location: Nairobi, Kenya

clc;
clear;
close all;

%% 1. Locate project folders

scriptFolder = fileparts(mfilename('fullpath'));
projectFolder = fileparts(scriptFolder);

dataFolder = fullfile(projectFolder, 'data');
resultsFolder = fullfile(projectFolder, 'results');

if ~exist(resultsFolder, 'dir')
    mkdir(resultsFolder);
end

%% 2. Import the cleaned delivery dataset

DeliveryData = readtable( ...
    fullfile(dataFolder, 'delivery_data.csv'));

Depot = readtable( ...
    fullfile(dataFolder, 'depot_data.csv'));

%% 3. Combine depot and customer coordinates

LocationNames = [
    string(Depot.Location);
    string(DeliveryData.Location)
];

Latitude = [
    Depot.Latitude;
    DeliveryData.Latitude
];

Longitude = [
    Depot.Longitude;
    DeliveryData.Longitude
];

% Traffic category for each location
% Depot is assumed to have moderate traffic.

TrafficCategory = [
    "Moderate";
    string(DeliveryData.TrafficCategory)
];

NumberOfLocations = length(LocationNames);

fprintf('Number of locations: %d\n', NumberOfLocations);

%% 4. Initialize distance matrix

DistanceMatrix = zeros( ...
    NumberOfLocations, NumberOfLocations);

% Earth radius in kilometres
EarthRadius = 6371;

% Approximate road-distance adjustment factor
RoadFactor = 1.25;

%% 5. Calculate Haversine distances

for i = 1:NumberOfLocations

    for j = 1:NumberOfLocations

        lat1 = deg2rad(Latitude(i));
        lon1 = deg2rad(Longitude(i));

        lat2 = deg2rad(Latitude(j));
        lon2 = deg2rad(Longitude(j));

        dlat = lat2 - lat1;
        dlon = lon2 - lon1;

        a = sin(dlat/2)^2 + ...
            cos(lat1)*cos(lat2)*sin(dlon/2)^2;

        c = 2 * atan2(sqrt(a), sqrt(1-a));

        StraightDistance = EarthRadius * c;

        % Approximate road distance
        DistanceMatrix(i,j) = ...
            StraightDistance * RoadFactor;

    end

end

%% 6. Define traffic congestion factors

TrafficFactor = zeros(NumberOfLocations,1);

for i = 1:NumberOfLocations

    if TrafficCategory(i) == "Low"

        TrafficFactor(i) = 1.0;

    elseif TrafficCategory(i) == "Moderate"

        TrafficFactor(i) = 1.25;

    elseif TrafficCategory(i) == "High"

        TrafficFactor(i) = 1.60;

    end

end

%% 7. Calculate estimated travel-time matrix

% Assumed average speed under free-flow conditions
BaseSpeed = 30; % kilometres per hour

TravelTimeMatrix = zeros( ...
    NumberOfLocations, NumberOfLocations);

for i = 1:NumberOfLocations

    for j = 1:NumberOfLocations

        % Average traffic factor between two locations
        AverageTraffic = ...
            (TrafficFactor(i) + TrafficFactor(j))/2;

        TravelTimeMatrix(i,j) = ...
            (DistanceMatrix(i,j)/BaseSpeed)*60 ...
            * AverageTraffic;

    end

end

%% 8. Display distance matrix

fprintf('\nDISTANCE MATRIX (KM)\n');

disp(array2table(DistanceMatrix, ...
    'RowNames', cellstr(LocationNames)));

%% 9. Display travel-time matrix

fprintf('\nESTIMATED TRAVEL-TIME MATRIX (MINUTES)\n');

disp(array2table(TravelTimeMatrix, ...
    'RowNames', cellstr(LocationNames)));

%% 10. Export matrices to CSV

VariableNames = cellstr( ...
    matlab.lang.makeUniqueStrings( ...
    matlab.lang.makeValidName(LocationNames)));

DistanceTable = array2table( ...
    DistanceMatrix, ...
    'VariableNames', VariableNames);

DistanceTable = addvars( ...
    DistanceTable, LocationNames, ...
    'Before', 1, 'NewVariableNames', 'Location');

TimeTable = array2table( ...
    TravelTimeMatrix, ...
    'VariableNames', VariableNames);

TimeTable = addvars( ...
    TimeTable, LocationNames, ...
    'Before', 1, 'NewVariableNames', 'Location');

writetable(DistanceTable, ...
    fullfile(dataFolder, 'distance_matrix.csv'));

writetable(TimeTable, ...
    fullfile(dataFolder, 'travel_time_matrix.csv'));

%% 11. Summary

fprintf('\nDISTANCE MATRIX SUMMARY\n');

fprintf('Total locations: %d\n', NumberOfLocations);

fprintf('Distance matrix dimensions: %d x %d\n', ...
    size(DistanceMatrix,1), size(DistanceMatrix,2));

fprintf('Travel-time matrix dimensions: %d x %d\n', ...
    size(TravelTimeMatrix,1), size(TravelTimeMatrix,2));

fprintf('Maximum estimated road distance: %.2f km\n', ...
    max(DistanceMatrix(:)));

fprintf('Maximum estimated travel time: %.2f minutes\n', ...
    max(TravelTimeMatrix(:)));

fprintf('\nStage 2 completed successfully.\n');
