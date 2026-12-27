% script_study_Timespace_obstacleField
% Plans the fastest route through a field of 20 obstacles, each with a random
% velocity, to a finish that moves too. Needs the VGraph library's 3D visibility graph
% (Studies/README.md).
%
% How to run: run script_demo_Timespace first, then this script by name.
%
% This script was written in summer 2023 by Steve Harnett
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2023, summer by Steve Harnett
% - first write of the script
%
% 2025_10_06 by Sean Brennan, sbrennan@psu.edu
% - removed calls to older functions
%
% 2026_12_24 to 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In BoundedAStar: script_test_3d_polytope_multiple, then
%   % script_study_3d_polytope_multiple
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from BoundedAStar. The route is planned with MATLAB's own
%   % shortest-path search, so AStar, PlannerTools and BoundedAStar are not
%   % needed. Same cost as before
% - Plans once. The loop that was to time ten runs stopped in its first one
% - The plots use this repo's functions; the slow plots of every edge are gone
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Uses fcn_VGraph_3dGraphGlobal of VGraph_v2026_12_26, where the 3D
%   % visibility graph lives now. Same graph and same routes

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Settings
dt = 5;                          % the time between added points
speedLimit = 0.12;               % the farthest the vehicle goes in one unit of time
maxTranslationDistance = 0.15;   % the farthest an obstacle moves
finalTime = 20;                  % when the motion ends
animationFile = '';              % a GIF file name saves an animation; '' does not
rng(10);                         % the same random motion every time

fcn_INTERNAL_checkSetup;

%% The obstacles: a map made with MapGen (Data/README_DATA.md), then set in motion
mapData = load('shrunk_polytopes.mat');
timeSpacePolytopes = fcn_Timespace_makePolyhedraFromPolygons(mapData.shrunk_polytopes, maxTranslationDistance, finalTime);

%% The start, and the finish, which moves
start = [0 0.5 0];
finish = fcn_Timespace_interpolateRouteInTime([1 0.5 0; 0.7 0.2 20], dt);

%% Faces, triangles, and more corners for the route to pass
timeSpacePolytopes = fcn_Timespace_makeFacetsFromVerts(timeSpacePolytopes);
allSurfels = fcn_Timespace_makeSurfelsFromFacets(timeSpacePolytopes);
[denseVertices, timeSpacePolytopes] = fcn_Timespace_interpolatePolytopesInTime(timeSpacePolytopes, dt);

%% Which points can be reached from which, then the cheapest route
points = [denseVertices(:,1:3); start; finish];
startRow = size(denseVertices,1)+1;
finishRows = startRow+1:size(points,1);
fprintf(1,'Making the visibility graph (about 10 s)...\n');
visibilityGraph = fcn_VGraph_3dGraphGlobal(denseVertices(:,1:3), start, finish, allSurfels, speedLimit, timeSpacePolytopes);
[~, route] = fcn_INTERNAL_planRoute(visibilityGraph, points, startRow, finishRows, 3); % the fastest route

%% The result
routeLength = sum(vecnorm(diff(route(:,1:2)),2,2));
fprintf(1,'Route of %.0f points: time %.3f, distance %.3f\n', size(route,1), route(end,3)-route(1,3), routeLength);
fcn_INTERNAL_plotRoute(1, timeSpacePolytopes, start, finish, route, sprintf('Fastest route through 20 moving obstacles: time %.1f, distance %.2f', route(end,3)-route(1,3), routeLength));

if ~isempty(animationFile)
    animationStep = 0.25; % closer in time, for a smoother animation
    routeDense = fcn_Timespace_interpolateRouteInTime(route, animationStep);
    finishDense = fcn_Timespace_interpolateRouteInTime(finish, animationStep);
    fcn_Timespace_animatePathPlan(start, finishDense, timeSpacePolytopes, routeDense, animationStep, [0 1], [0 1], FileName=animationFile);
end

%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_checkSetup
function fcn_INTERNAL_checkSetup
% Stops with a clear message if something this study needs is missing
if ~exist('fcn_Timespace_makeFacetsFromVerts','file')
    error('Run script_demo_Timespace first, from the repo root: it puts this repo''s folders on the path.');
end
if ~exist('fcn_VGraph_3dGraphGlobal','file')
    error(['This study needs the 3D visibility graph, fcn_VGraph_3dGraphGlobal, of the VGraph library, which Timespace does ' ...
        'not install. See Studies/README.md, "What the studies need", for how to get it.']);
end
end % Ends fcn_INTERNAL_checkSetup

%% fcn_INTERNAL_planRoute
function [cost, route] = fcn_INTERNAL_planRoute(visibilityGraph, points, startRow, finishRows, costColumns)
% The cheapest route from the start to any of the finishes, with MATLAB's own
% shortest-path search. visibilityGraph(i,j) is 1 where point j can be
% reached from point i. A leg costs the distance between its ends in the
% columns costColumns: [1 2] for distance, 3 for time, [1 2 3] for both. The
% cost is Inf, and the route empty, if no finish can be reached
[from, to] = find(visibilityGraph);
isLeg = from~=to; % not from a point to itself
from = from(isLeg);
to = to(isLeg);
legCosts = vecnorm(points(from,costColumns)-points(to,costColumns),2,2);
legs = digraph(from, to, legCosts, size(points,1));
[~, bestFinish] = min(distances(legs, startRow, finishRows));
[routeRows, cost] = shortestpath(legs, startRow, finishRows(bestFinish));
route = points(routeRows,:);
end % Ends fcn_INTERNAL_planRoute

%% fcn_INTERNAL_plotRoute
function axesHandle = fcn_INTERNAL_plotRoute(figNum, timeSpacePolytopes, start, finish, route, titleText)
% The obstacles in timespace, the start, the finish at each time, and the route
figHandle = figure(figNum);
clf(figHandle);
fcn_Timespace_makeSurfelsFromFacets(timeSpacePolytopes, FigNum=figNum);
axesHandle = gca(figHandle);
plot3(axesHandle, start(1), start(2), start(3), 'x', 'Color',[0 0.6 0], 'MarkerSize',10, 'LineWidth',2, 'DisplayName','Start');
plot3(axesHandle, finish(:,1), finish(:,2), finish(:,3), 'rx', 'MarkerSize',8, 'LineWidth',2, 'DisplayName','Finish, at each time');
if ~isempty(route)
    plot3(axesHandle, route(:,1), route(:,2), route(:,3), 'b-', 'LineWidth',3, 'DisplayName','Route');
end
title(axesHandle, titleText);
legend(axesHandle, 'Location','northeastoutside');
end % Ends fcn_INTERNAL_plotRoute
