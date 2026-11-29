
function FoodDeliveryApp
%% FOOD DELIVERY ROUTE OPTIMIZATION SYSTEM
% DSA Capstone Project
% Interactive MATLAB Application
% Location: Nairobi, Kenya
%
% Algorithms:
% 1. Nearest Neighbor
% 2. Genetic Algorithm
% 3. Simulated Annealing
%
% Note: The dataset and traffic estimates are illustrative.

clc;

%% 1. Locate project folders

scriptFolder = fileparts(mfilename('fullpath'));
projectFolder = fileparts(scriptFolder);

dataFolder = fullfile(projectFolder, 'data');
resultsFolder = fullfile(projectFolder, 'results');

if ~exist(resultsFolder, 'dir')
    mkdir(resultsFolder);
end

%% 2. Load project datasets

try
    DeliveryData = readtable( ...
        fullfile(dataFolder, 'delivery_data.csv'));

    DepotData = readtable( ...
        fullfile(dataFolder, 'depot_data.csv'));

    TimeTable = readtable( ...
        fullfile(dataFolder, 'travel_time_matrix.csv'));

catch ME
    errordlg(['Unable to load project data. Check that all three CSV files exist in the data folder.' newline ME.message], ...
        'Data Loading Error');
    return;
end

% Extract numeric travel-time matrix
numericColumns = varfun(@isnumeric, TimeTable, ...
    'OutputFormat', 'uniform');

TravelTimeMatrix = table2array( ...
    TimeTable(:, numericColumns));

NumberOfLocations = size(TravelTimeMatrix, 1);
NumberOfCustomers = height(DeliveryData);

% Check matrix dimensions
if size(TravelTimeMatrix, 2) ~= NumberOfLocations || ...
        NumberOfLocations ~= NumberOfCustomers + 1

    errordlg('The travel-time matrix dimensions do not match the delivery dataset.', ...
        'Data Error');
    return;
end

% Combine depot and customer coordinates
Latitude = [DepotData.Latitude(1); DeliveryData.Latitude];
Longitude = [DepotData.Longitude(1); DeliveryData.Longitude];

LocationNames = ["Restaurant Depot"; ...
    string(DeliveryData.Location)];

%% 3. Create application window

fig = uifigure( ...
    'Name', 'Food Delivery Route Optimization System', ...
    'Position', [100 100 1250 760], ...
    'Color', [0.96 0.97 0.98]);

% Main heading
uilabel(fig, ...
    'Text', 'FOOD DELIVERY ROUTE OPTIMIZATION SYSTEM', ...
    'Position', [25 710 900 35], ...
    'FontSize', 22, ...
    'FontWeight', 'bold');

uilabel(fig, ...
    'Text', 'Nairobi, Kenya | Delivery Route Planning and Optimization', ...
    'Position', [27 687 850 22], ...
    'FontSize', 12, ...
    'FontColor', [0.35 0.35 0.35]);

%% 4. Create control panel

panel = uipanel(fig, ...
    'Title', 'SYSTEM CONTROLS', ...
    'Position', [20 20 340 645], ...
    'FontWeight', 'bold');

uilabel(panel, ...
    'Text', 'Number of delivery locations', ...
    'Position', [20 580 280 25]);

uilabel(panel, ...
    'Text', sprintf('%d locations', NumberOfLocations), ...
    'Position', [20 550 280 30], ...
    'FontSize', 19, ...
    'FontWeight', 'bold');

uilabel(panel, ...
    'Text', 'Select Optimization Algorithm', ...
    'Position', [20 495 280 25], ...
    'FontWeight', 'bold');

algorithmDropdown = uidropdown(panel, ...
    'Items', {'Nearest Neighbor', ...
              'Genetic Algorithm', ...
              'Simulated Annealing'}, ...
    'Value', 'Genetic Algorithm', ...
    'Position', [20 460 290 30]);

% Run optimization button
uibutton(panel, ...
    'Text', 'RUN OPTIMIZATION', ...
    'Position', [20 405 290 40], ...
    'BackgroundColor', [0.10 0.45 0.75], ...
    'FontColor', [1 1 1], ...
    'FontWeight', 'bold', ...
    'ButtonPushedFcn', @runSelectedAlgorithm);

% Compare algorithms button
uibutton(panel, ...
    'Text', 'COMPARE ALL ALGORITHMS', ...
    'Position', [20 350 290 40], ...
    'BackgroundColor', [0.12 0.58 0.38], ...
    'FontColor', [1 1 1], ...
    'FontWeight', 'bold', ...
    'ButtonPushedFcn', @compareAlgorithms);

%% 5. Results display

uilabel(panel, ...
    'Text', 'OPTIMIZATION RESULTS', ...
    'Position', [20 300 290 25], ...
    'FontSize', 13, ...
    'FontWeight', 'bold');

resultLabel = uilabel(panel, ...
    'Text', 'Run an optimization to see results.', ...
    'Position', [20 220 290 75], ...
    'FontSize', 12, ...
    'WordWrap', 'on');

uilabel(panel, ...
    'Text', 'RECOMMENDED DELIVERY ROUTE', ...
    'Position', [20 185 290 25], ...
    'FontWeight', 'bold');

routeArea = uitextarea(panel, ...
    'Position', [20 90 290 90], ...
    'Editable', 'off', ...
    'Value', {'Route will appear here.'});

uilabel(panel, ...
    'Text', 'Preparation times are displayed in the source dataset but are not added to the travel-time objective.', ...
    'Position', [20 15 295 65], ...
    'WordWrap', 'on', ...
    'FontSize', 10, ...
    'FontColor', [0.35 0.35 0.35]);

%% 6. Route visualization area

routeAxes = uiaxes(fig, ...
    'Position', [390 200 830 475]);

title(routeAxes, 'Optimized Delivery Route');
xlabel(routeAxes, 'Longitude');
ylabel(routeAxes, 'Latitude');
grid(routeAxes, 'on');

%% 7. Algorithm comparison table

uilabel(fig, ...
    'Text', 'ALGORITHM PERFORMANCE COMPARISON', ...
    'Position', [390 155 800 25], ...
    'FontSize', 13, ...
    'FontWeight', 'bold');

comparisonTable = uitable(fig, ...
    'Position', [390 20 830 125], ...
    'ColumnName', {'Algorithm', 'Estimated Travel Time (Minutes)'}, ...
    'ColumnWidth', {250, 250}, ...
    'Data', cell(0,2));

%% 8. Run selected algorithm

    function runSelectedAlgorithm(~, ~)

        selectedAlgorithm = algorithmDropdown.Value;

        [BestRoute, BestTime] = runOptimizer( ...
            selectedAlgorithm, TravelTimeMatrix);

        displayResults( ...
            BestRoute, BestTime, selectedAlgorithm);

        comparisonTable.Data = { ...
            selectedAlgorithm, BestTime};

    end

%% 9. Compare all algorithms

    function compareAlgorithms(~, ~)

        algorithms = { ...
            'Nearest Neighbor', ...
            'Genetic Algorithm', ...
            'Simulated Annealing'};

        allTimes = zeros(3,1);
        allRoutes = cell(3,1);

        for k = 1:3

            [allRoutes{k}, allTimes(k)] = ...
                runOptimizer(algorithms{k}, TravelTimeMatrix);

        end

        comparisonTable.Data = [ ...
            algorithms', num2cell(allTimes)];

        [BestTime, bestIndex] = min(allTimes);

        displayResults( ...
            allRoutes{bestIndex}, ...
            BestTime, algorithms{bestIndex});

        % Save comparison results
        ComparisonResults = table( ...
            string(algorithms'), ...
            allTimes, ...
            'VariableNames', ...
            {'Algorithm','EstimatedTravelTime'});

        writetable(ComparisonResults, ...
            fullfile(resultsFolder, ...
            'application_algorithm_comparison.csv'));

        % Display comparison chart
        figure('Name', 'Algorithm Performance Comparison');

        bar(allTimes);

        set(gca, ...
            'XTick', 1:3, ...
            'XTickLabel', algorithms);

        ylabel('Estimated Travel Time (Minutes)');
        title('Delivery Route Algorithm Comparison');
        grid on;

        saveas(gcf, ...
            fullfile(resultsFolder, ...
            'application_algorithm_comparison.png'));

    end

%% 10. Display optimized route and results

    function displayResults(route, travelTime, algorithm)

        resultLabel.Text = sprintf( ...
            'Algorithm: %s\nEstimated travel time: %.2f minutes\nCustomers visited: %d', ...
            algorithm, travelTime, NumberOfCustomers);

        % Display route sequence
        routeNames = LocationNames(route);

        routeArea.Value = cellstr( ...
            join(routeNames, ' -> '));

        % Draw route
        cla(routeAxes);

        hold(routeAxes, 'on');

        plot(routeAxes, ...
            Longitude(route), ...
            Latitude(route), ...
            '-o', ...
            'LineWidth', 2, ...
            'MarkerSize', 7);

        scatter(routeAxes, ...
            Longitude(1), Latitude(1), ...
            100, 's', 'filled', ...
            'MarkerFaceColor', [0.85 0.15 0.15]);

        scatter(routeAxes, ...
            Longitude(2:end), Latitude(2:end), ...
            45, 'filled', ...
            'MarkerFaceColor', [0.1 0.45 0.85]);

        for j = 1:NumberOfLocations

            text(routeAxes, ...
                Longitude(j), Latitude(j), ...
                ['  ' char(LocationNames(j))], ...
                'FontSize', 8);

        end

        title(routeAxes, ...
            ['Optimized Route - ' algorithm]);

        xlabel(routeAxes, 'Longitude');
        ylabel(routeAxes, 'Latitude');

        legend(routeAxes, ...
            {'Delivery Route', 'Restaurant Depot', ...
            'Customer Locations'}, ...
            'Location', 'best');

        grid(routeAxes, 'on');

        hold(routeAxes, 'off');

    end

end

%% ==========================================================
% OPTIMIZATION ALGORITHMS
% ==========================================================

function [BestRoute, BestTime] = runOptimizer(algorithm, T)

NumberOfLocations = size(T,1);
NumberOfCustomers = NumberOfLocations - 1;

Depot = 1;
Customers = 2:NumberOfLocations;

routeCost = @(route) sum(T(sub2ind( ...
    size(T), route(1:end-1), route(2:end))));

rng(456);

%% NEAREST NEIGHBOR

if strcmp(algorithm, 'Nearest Neighbor')

    Unvisited = Customers;
    Current = Depot;

    BestRoute = Depot;

    while ~isempty(Unvisited)

        [~, index] = min(T(Current, Unvisited));

        Next = Unvisited(index);

        BestRoute(end+1) = Next;

        Current = Next;

        Unvisited(index) = [];

    end

    BestRoute(end+1) = Depot;

    BestTime = routeCost(BestRoute);

%% GENETIC ALGORITHM

elseif strcmp(algorithm, 'Genetic Algorithm')

    PopulationSize = 60;
    Generations = 150;
    MutationRate = 0.15;

    Population = zeros(PopulationSize, NumberOfCustomers);

    for i = 1:PopulationSize
        Population(i,:) = randperm(NumberOfCustomers);
    end

    for generation = 1:Generations

        Fitness = zeros(PopulationSize,1);

        for i = 1:PopulationSize

            route = [Depot, Population(i,:)+1, Depot];

            Fitness(i) = routeCost(route);

        end

        [~, order] = sort(Fitness);

        Population = Population(order,:);

        NewPopulation = zeros(size(Population));

        % Preserve best individual
        NewPopulation(1,:) = Population(1,:);

        for i = 2:2:PopulationSize

            p1 = Population(randi(PopulationSize),:);
            p2 = Population(randi(PopulationSize),:);

            % Order crossover
            cut = sort(randperm(NumberOfCustomers,2));

            child1 = orderCrossover(p1,p2,cut);
            child2 = orderCrossover(p2,p1,cut);

            % Swap mutation
            if rand < MutationRate
                child1 = swapMutation(child1);
            end

            if rand < MutationRate
                child2 = swapMutation(child2);
            end

            NewPopulation(i,:) = child1;

            if i+1 <= PopulationSize
                NewPopulation(i+1,:) = child2;
            end

        end

        Population = NewPopulation;

    end

    % Find final best route
    BestTime = inf;

    for i = 1:PopulationSize

        route = [Depot, Population(i,:)+1, Depot];

        cost = routeCost(route);

        if cost < BestTime

            BestTime = cost;

            BestRoute = route;

        end

    end

%% SIMULATED ANNEALING

elseif strcmp(algorithm, 'Simulated Annealing')

    InitialTemperature = 50;
    CoolingRate = 0.9995;
    MaximumIterations = 15000;

    Temperature = InitialTemperature;

    CurrentRoute = [Depot, ...
        Customers(randperm(NumberOfCustomers)), Depot];

    CurrentCost = routeCost(CurrentRoute);

    BestRoute = CurrentRoute;
    BestTime = CurrentCost;

    for iteration = 1:MaximumIterations

        NewRoute = CurrentRoute;

        positions = randperm(NumberOfCustomers,2) + 1;

        NewRoute(positions) = NewRoute(fliplr(positions));

        NewCost = routeCost(NewRoute);

        Delta = NewCost - CurrentCost;

        if Delta < 0 || rand < exp(-Delta/Temperature)

            CurrentRoute = NewRoute;

            CurrentCost = NewCost;

        end

        if CurrentCost < BestTime

            BestTime = CurrentCost;

            BestRoute = CurrentRoute;

        end

        Temperature = Temperature * CoolingRate;

    end

else

    error('Unknown optimization algorithm.');

end

end

%% ORDER CROSSOVER FUNCTION

function child = orderCrossover(parent1,parent2,cut)

n = length(parent1);

child = zeros(1,n);

child(cut(1):cut(2)) = ...
    parent1(cut(1):cut(2));

remaining = parent2(~ismember(parent2,child));

emptyPositions = find(child == 0);

child(emptyPositions) = remaining;

end

%% SWAP MUTATION FUNCTION

function mutated = swapMutation(route)

mutated = route;

positions = randperm(length(route),2);

mutated(positions) = mutated(fliplr(positions));

end
