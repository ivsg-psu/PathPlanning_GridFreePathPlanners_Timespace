% script_study_Timespace_threadpulling
% Shortens a route by planning again from points along it, like pulling a
% loose thread tight, in a field of 20 moving obstacles. Needs the 3D
% visibility graph (Studies/README.md).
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
% - removed addpath calls and calls to older functions
%
% 2026_12_23 to 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In BoundedAStar: script_test_3d_polytope_multiple_threadpulling, then
%   % script_study_3d_polytope_multiple_threadpulling
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from BoundedAStar. The routes are planned with MATLAB's own
%   % shortest-path search, so AStar, PlannerTools and BoundedAStar are not
%   % needed. Same costs as before
% - The part that was switched off (planning again with all corners and the
%   % points along the route) is gone
% - The plots use this repo's functions; the slow plots of every edge are gone
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Uses fcn_VGraph_3dGraphGlobal of VGraph_v2026_12_26, where the 3D
%   % visibility graph lives now. Same graph and same routes
% - The second route is drawn as a solid line, not a dotted one

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Settings
dt = 4;             % the time between added points
speedLimit = 0.12;  % the farthest the vehicle goes in one unit of time

fcn_INTERNAL_checkSetup;

%% The obstacles, already in motion and with their faces (Data/README_DATA.md)
mapData = load('threadpulling_polytopes.mat');
timeSpacePolytopes = mapData.time_space_polytopes;

%% The start, and the finish, which moves
start = [0 0.5 0];
finish = fcn_Timespace_interpolateRouteInTime([1 0.5 0; 1 0.2 20], dt);

%% Triangles, and more corners for the route to pass
allSurfels = fcn_Timespace_makeSurfelsFromFacets(timeSpacePolytopes);
[denseVertices, timeSpacePolytopes] = fcn_Timespace_interpolatePolytopesInTime(timeSpacePolytopes, dt);

%% The first route: the shortest one through the corners
points = [denseVertices(:,1:3); start; finish];
startRow = size(denseVertices,1)+1;
finishRows = startRow+1:size(points,1);
fprintf(1,'Making the visibility graph (about 15 s)...\n');
visibilityGraph = fcn_VGraph_3dGraphGlobal(denseVertices(:,1:3), start, finish, allSurfels, speedLimit, timeSpacePolytopes);
[firstLength, firstRoute] = fcn_INTERNAL_planRoute(visibilityGraph, points, startRow, finishRows, 1:2);

%% The second route: only from the points along the first one
routePoints = fcn_Timespace_interpolateRouteInTime(firstRoute, dt);
numPoints = size(routePoints,1);
visibilityGraph = fcn_VGraph_3dGraphGlobal(routePoints(2:end-1,:), routePoints(1,:), routePoints(end,:), allSurfels, speedLimit, timeSpacePolytopes);
% The graph has the points in the order: middle ones, start, finish
orderedPoints = routePoints([2:numPoints-1 1 numPoints],:);
[secondLength, secondRoute] = fcn_INTERNAL_planRoute(visibilityGraph, orderedPoints, numPoints-1, numPoints, 1:2);

%% The result
fprintf(1,'First route: distance %.4f. After threadpulling: distance %.4f\n', firstLength, secondLength);
axesHandle = fcn_INTERNAL_plotRoute(1, timeSpacePolytopes, start, finish, firstRoute, ...
    sprintf('Threadpulling: distance %.4f, then %.4f', firstLength, secondLength));
plot3(axesHandle, routePoints(:,1), routePoints(:,2), routePoints(:,3), 'm+', 'MarkerSize',8, 'LineWidth',1.5, 'DisplayName','Points along the route');
plot3(axesHandle, secondRoute(:,1), secondRoute(:,2), secondRoute(:,3), '-', 'Color',[0.85 0.325 0.098], 'LineWidth',1.5, 'DisplayName','Route after threadpulling');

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
