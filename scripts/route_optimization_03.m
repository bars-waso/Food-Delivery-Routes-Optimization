
%% CAPSTONE PROJECT 1
% Optimizing Delivery Routes for a Food Delivery Service
% Stage 3: Route Optimization
% Algorithms: Nearest Neighbor and Genetic Algorithm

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

%% 2. Import travel-time matrix

TimeTable = readtable( ...
    fullfile(dataFolder, 'travel_time_matrix.csv'));

TravelTimeMatrix = table2array(TimeTable(:, 2:end));

LocationNames = string(TimeTable.Location);

NumberOfLocations = size(TravelTimeMatrix, 1);

% Location 1 is the restaurant depot
Depot = 1;

% Remaining locations are customers
Customers = 2:NumberOfLocations;

NumberOfCustomers = length(Customers);

%% 3. Define route evaluation function

% A route begins and ends at the depot.
% Example: [1 3 2 5 ... 1]

routeCost = @(route) sum( ...
    TravelTimeMatrix(sub2ind( ...
    size(TravelTimeMatrix), ...
    route(1:end-1), route(2:end))));

%% 4. Nearest Neighbor algorithm

currentLocation = Depot;

Unvisited = Customers;

NNRoute = Depot;

while ~isempty(Unvisited)

    [~, position] = min( ...
        TravelTimeMatrix(currentLocation, Unvisited));

    NextLocation = Unvisited(position);

    NNRoute(end+1) = NextLocation;

    Unvisited(position) = [];

    currentLocation = NextLocation;

end

% Return to restaurant depot
NNRoute(end+1) = Depot;

NNTime = routeCost(NNRoute);

%% 5. Genetic Algorithm settings

PopulationSize = 80;
NumberOfGenerations = 300;
MutationRate = 0.15;
EliteCount = 4;

rng(123);

%% 6. Initialize population

Population = zeros(PopulationSize, NumberOfCustomers);

for i = 1:PopulationSize
    Population(i,:) = Customers(randperm(NumberOfCustomers));
end

BestRoute = [];
BestTime = inf;

%% 7. Genetic Algorithm optimization

for generation = 1:NumberOfGenerations

    Fitness = zeros(PopulationSize, 1);

    % Evaluate every route
    for i = 1:PopulationSize

        CurrentRoute = [Depot, Population(i,:), Depot];

        Fitness(i) = routeCost(CurrentRoute);

    end

    % Sort population by route cost
    [Fitness, order] = sort(Fitness);

    Population = Population(order,:);

    % Preserve best route found
    if Fitness(1) < BestTime

        BestTime = Fitness(1);

        BestRoute = [Depot, Population(1,:), Depot];

    end

    % Create next generation
    NewPopulation = zeros(PopulationSize, NumberOfCustomers);

    % Elitism: retain best individuals
    NewPopulation(1:EliteCount,:) = ...
        Population(1:EliteCount,:);

    for i = EliteCount+1:PopulationSize

        %% Tournament selection

        candidates = randi(PopulationSize, 1, 3);

        [~, winner] = min(Fitness(candidates));

        Parent1 = Population(candidates(winner),:);

        candidates = randi(PopulationSize, 1, 3);

        [~, winner] = min(Fitness(candidates));

        Parent2 = Population(candidates(winner),:);

        %% Order crossover

        points = sort(randperm(NumberOfCustomers, 2));

        left = points(1);
        right = points(2);

        Child = zeros(1, NumberOfCustomers);

        Child(left:right) = Parent1(left:right);

        Remaining = Parent2(~ismember(Parent2, Child));

        positions = [right+1:NumberOfCustomers, 1:left-1];

        Child(positions) = Remaining;

        %% Swap mutation

        if rand < MutationRate

            mutationPoints = randperm(NumberOfCustomers, 2);

            Child(mutationPoints) = ...
                Child(fliplr(mutationPoints));

        end

        NewPopulation(i,:) = Child;

    end

    Population = NewPopulation;

end

%% 8. Display results

fprintf('\nNEAREST NEIGHBOR RESULTS\n');

fprintf('Route: ');

disp(NNRoute);

fprintf('Estimated travel time: %.2f minutes\n', NNTime);

fprintf('\nGENETIC ALGORITHM RESULTS\n');

fprintf('Best route: ');

disp(BestRoute);

fprintf('Estimated travel time: %.2f minutes\n', BestTime);

%% 9. Calculate improvement

TimeSaved = NNTime - BestTime;

PercentageImprovement = ...
    (TimeSaved / NNTime) * 100;

fprintf('\nOPTIMIZATION COMPARISON\n');

fprintf('Nearest Neighbor time: %.2f minutes\n', NNTime);

fprintf('Genetic Algorithm time: %.2f minutes\n', BestTime);

fprintf('Estimated time saved: %.2f minutes\n', TimeSaved);

fprintf('Percentage improvement: %.2f%%\n', ...
    PercentageImprovement);

%% 10. Save optimization results

Algorithm = ["Nearest Neighbor"; "Genetic Algorithm"];

EstimatedTravelTime = [NNTime; BestTime];

ResultsTable = table( ...
    Algorithm, EstimatedTravelTime);

writetable(ResultsTable, ...
    fullfile(resultsFolder, 'optimization_results.csv'));

save(fullfile(resultsFolder, 'optimized_routes.mat'), ...
    'NNRoute', 'BestRoute', 'NNTime', 'BestTime', ...
    'TravelTimeMatrix', 'LocationNames');

fprintf('\nStage 3 completed successfully.\n');
