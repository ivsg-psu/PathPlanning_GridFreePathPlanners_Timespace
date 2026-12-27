% script_study_Timespace_threePolytopes
% Plans a route past three moving triangles, drawn by hand, to a finish that
% moves too. Needs the VGraph library's 3D visibility graph (Studies/README.md).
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
% - removed addpath calls
%
% 2026_12_24 to 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In BoundedAStar: script_test_3d_polytope, then script_study_3d_polytope
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from BoundedAStar. The route is planned with MATLAB's own
%   % shortest-path search, so AStar, PlannerTools and BoundedAStar are not
%   % needed. Same route and cost as before
% - The plots use this repo's functions; the plot of the speed limit and the
%   % slow plot of every edge are gone
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Uses fcn_VGraph_3dGraphGlobal of VGraph_v2026_12_26, where the 3D
%   % visibility graph lives now. Same graph and same routes

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Settings
dt = 1;                     % the time between added points
speedLimit = 1/1.25;        % the farthest the vehicle goes in one unit of time
animationFile = '';         % a GIF file name saves an animation; '' does not

fcn_INTERNAL_checkSetup;

%% The obstacles: one row per corner per time: x, y, time and corner number
clear timeSpacePolytopes
timeSpacePolytopes(1).vertices = [1 1 0 1; 1.5 2 0 2; 2 1 0 3; 2 2 20 1; 2.5 3 20 2; 3 2 20 3; 1 1 30 1; 1.5 2 30 2; 2 1 30 3];
timeSpacePolytopes(2).vertices = [1 1 0 1; 1 3 0 2; 1.25 4 0 3; 1 2 20 1; 1 4 20 2; 1.25 5 20 3; 1 1 30 1; 1 3 30 2; 1.25 4 30 3];
timeSpacePolytopes(3).vertices = [2 4 0 1; 2 5 0 2; 2.5 5 0 3; 2 6 20 1; 2 7 20 2; 2.5 7 20 3; 2 4 30 1; 2 5 30 2; 2.5 5 30 3];

%% The start, and the finish, which moves from time 21 to time 31
start = [2.5 7 0];
finish = fcn_Timespace_interpolateRouteInTime([1.5 -1 21; 2 -1 31], dt);

%% Faces, triangles, and more corners for the route to pass
timeSpacePolytopes = fcn_Timespace_makeFacetsFromVerts(timeSpacePolytopes);
allSurfels = fcn_Timespace_makeSurfelsFromFacets(timeSpacePolytopes);
[denseVertices, timeSpacePolytopes] = fcn_Timespace_interpolatePolytopesInTime(timeSpacePolytopes, dt);

%% Which points can be reached from which, then the cheapest route
points = [denseVertices(:,1:3); start; finish];
startRow = size(denseVertices,1)+1;
finishRows = startRow+1:size(points,1);
visibilityGraph = fcn_VGraph_3dGraphGlobal(denseVertices(:,1:3), start, finish, allSurfels, speedLimit, timeSpacePolytopes);
[cost, route] = fcn_INTERNAL_planRoute(visibilityGraph, points, startRow, finishRows, 1:3);

%% The result
routeLength = sum(vecnorm(diff(route(:,1:2)),2,2));
fprintf(1,'Route of %.0f points: time %.3f, distance %.3f, cost %.3f\n', size(route,1), route(end,3)-route(1,3), routeLength, cost);
fcn_INTERNAL_plotRoute(1, timeSpacePolytopes, start, finish, route, sprintf('Route past three moving triangles: time %.1f, distance %.2f', route(end,3)-route(1,3), routeLength));

if ~isempty(animationFile)
    routeDense = fcn_Timespace_interpolateRouteInTime(route, dt);
    fcn_Timespace_animatePathPlan(start, finish, timeSpacePolytopes, routeDense, dt, [0 4], [-2 8], FileName=animationFile);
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
