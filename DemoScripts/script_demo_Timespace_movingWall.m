%% script_demo_Timespace_movingWall
% Demo: a wall that moves in the plane is a solid shape in x, y and time. The
% demo builds that shape step by step, and shows a route past it, first in
% timespace and then as the wall and the vehicle move.
%
% How to run: first run script_demo_Timespace from the repo root (it puts
% this repo's folders on the path), then either choose this demo from its
% menu, or type:
%       script_demo_Timespace_movingWall
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 4; script_demo_Timespace_movingWall
%
% It shows its work as panels in one figure, played by
% fcn_Timespace_demoPanels: the text at the top narrates each panel, and
% the buttons along the bottom go back and forward, pause, and change
% speed. It prints nothing to the Command Window. It ends when the reader
% presses Close (or q, or Escape) or closes the figure.
%
% This script was written on 2026_12_26 by S. Brennan
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.1 (2026-12-22)

% REVISION HISTORY:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of the script
% - Numbers and axes are in meters and seconds (Sean asked for units in
%   % another repo's demo)

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Settings for this demo
secondsPerStep = 2; % how long each step shows while playing

%% Check that this repo is set up
% Demo scripts use the repo's functions, so the path must be set first.
if ~exist('fcn_Timespace_makeFacetsFromVerts','file') || ~exist('fcn_Timespace_demoPanels','file')
	error('Run script_demo_Timespace first, from the repo root: it puts this repo''s folders on the path.');
end

%% The goal, and the panel to start at
% The menu sets demoMenuChoice just before it runs this script, so the
% figure carries the option's number. A reader (or an explanation file)
% may set demoStartPanel to open the demo at that panel.
if exist('demoMenuChoice','var')
	demoLabel = sprintf('Demo %s', demoMenuChoice);
	clear demoMenuChoice
else
	demoLabel = 'Demo';
end
goalText = sprintf('%s: a moving wall is a solid shape in x, y and time', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% This demo is in meters and seconds. (The functions take any units, as
% long as all inputs agree.)
% The wall, one row per corner per time: x, y, time and corner number. It
% moves by 2 m in y from 0 s to 10 s
clear timeSpacePolytopes
timeSpacePolytopes(1).vertices = [4 0 0 1; 5 0 0 2; 5 4 0 3; 4 4 0 4; 4 2 10 1; 5 2 10 2; 5 6 10 3; 4 6 10 4];

timeSpacePolytopes = fcn_Timespace_makeFacetsFromVerts(timeSpacePolytopes);
allSurfels = fcn_Timespace_makeSurfelsFromFacets(timeSpacePolytopes);
[denseVertices, timeSpacePolytopes] = fcn_Timespace_interpolatePolytopesInTime(timeSpacePolytopes, 2);

% A route over the top of the wall: x, y and time, one row per point. It is
% given here; a planner would find one like it
route = [0 3 0; 4 6 5; 9 3 10];
timeStep = 0.25;
routeDense = fcn_Timespace_interpolateRouteInTime(route, timeStep);

% What the drawing function needs, in one structure
sceneData.Vertices = timeSpacePolytopes(1).vertices;
sceneData.Flats = timeSpacePolytopes(1).flats;
sceneData.Sides = timeSpacePolytopes(1).sides;
sceneData.Surfels = allSurfels;
sceneData.DenseVertices = denseVertices;
sceneData.Route = route;
sceneData.RouteDense = routeDense;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): turn a wall that moves into a shape that stands still, so that a route past it can be planned'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({'Panel 2 (setup): the wall moves by 2 m in y, from 0 s to 10 s; seen from above, its places overlap'}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({'Panel 3: with time as the third axis, the wall at 0 s and at 10 s are two flats, one above the other'}, ...
	1, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({'Panel 4: each edge of the wall, moving from one time to the next, makes a side: together they close the shape'}, ...
	4, secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5: the faces are cut into %.0f triangles (surfels), which a planner can check a route against', size(allSurfels,1))}, ...
	1, secondsPerStep, drawStage(5)); ...
	fcn_INTERNAL_makePanel({'Panel 6: corners added every 2 s give a planner more points to route past'}, ...
	1, secondsPerStep, drawStage(6)); ...
	fcn_INTERNAL_makePanel({'Panel 7: a route is a line that goes up in time; this one passes over the top of the wall'}, ...
	1, secondsPerStep, drawStage(7)); ...
	fcn_INTERNAL_makePanel({'Panel 8: the same route seen from above, as time goes on: the vehicle and the wall both move'}, ...
	size(routeDense,1), 0.15, drawStage(8)); ...
	fcn_INTERNAL_makePanel({'Panel 9 (summary): a moving wall in the plane is a shape that stands still in x, y and time.'; ...
	'Notice: a route that stays outside that shape never meets the wall, at any time.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(7))];

%% Play the panels
fcn_Timespace_demoPanels(panels, Goal=goalText, FigureTag='script_demo_Timespace_movingWall', StartPanel=startPanel);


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

%% fcn_INTERNAL_makePanel
function panel = fcn_INTERNAL_makePanel(lines, numSteps, secondsPerStep, drawFunction)
% One panel, with the fields fcn_Timespace_demoPanels reads
panel.Lines = lines;
panel.Nsteps = numSteps;
panel.Seconds = secondsPerStep;
panel.DrawFcn = drawFunction;
end % Ends fcn_INTERNAL_makePanel

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex)
% Draws the scene of a stage into cleared axes: 1 the wall from above, 2 its
% places, 3 the flats, 4 the sides one by one, 5 the triangles, 6 the added
% corners, 7 the route, 8 the wall and the vehicle from above at one time.
stepLines = {};
wallColor = [0.3 0.5 1];
isFromAbove = any(stage==[1 2 8]);

grid(demoAxes,'on');
xlim(demoAxes,[-1 10]);
ylim(demoAxes,[-1 8]);
xlabel(demoAxes,'x (m)');
ylabel(demoAxes,'y (m)');
if isFromAbove
	axis(demoAxes,'equal');
	xlim(demoAxes,[-1 10]);
	ylim(demoAxes,[-1 8]);
else
	zlim(demoAxes,[0 10]);
	zlabel(demoAxes,'t (s)');
	view(demoAxes,[-35 25]);
end

if stage==1
	fcn_INTERNAL_fillWall(demoAxes, sceneData, 0, wallColor, 0.5, 'The wall at 0 s');
elseif stage==2
	fcn_INTERNAL_fillWall(demoAxes, sceneData, 0, wallColor, 0.5, 'The wall at 0 s');
	fcn_INTERNAL_fillWall(demoAxes, sceneData, 5, [0.5 0.5 0.5], 0.3, 'The wall at 5 s');
	fcn_INTERNAL_fillWall(demoAxes, sceneData, 10, [1 0.6 0], 0.3, 'The wall at 10 s');
elseif stage==8
	thisPoint = sceneData.RouteDense(stepIndex,:);
	fcn_INTERNAL_fillWall(demoAxes, sceneData, thisPoint(3), wallColor, 0.5, '');
	plot(demoAxes, sceneData.RouteDense(1:stepIndex,1), sceneData.RouteDense(1:stepIndex,2), 'k-', 'LineWidth',2);
	plot(demoAxes, thisPoint(1), thisPoint(2), 'ko', 'MarkerSize',10, 'MarkerFaceColor','r');
	stepLines = {sprintf('Time %.2f s: the vehicle (red) is at x = %.2f m, y = %.2f m', thisPoint(3), thisPoint(1), thisPoint(2))};
end

% The flats, and as many sides as this step shows
if stage==3 || stage==4
	flatNames = {'The wall at 0 s', 'The wall at 10 s'};
	for ith_flat = 1:2
		fcn_INTERNAL_fillFacet(demoAxes, sceneData.Flats(ith_flat,:), wallColor, flatNames{ith_flat});
	end
end
if stage==3
	% Each number sits a little outside its corner, away from the middle of
	% the wall at that time
	corners = sceneData.Vertices;
	middles = [repmat(mean(corners(1:4,1:2)),4,1); repmat(mean(corners(5:8,1:2)),4,1)];
	labelsXY = corners(:,1:2) + 0.5*sign(corners(:,1:2)-middles);
	text(demoAxes, labelsXY(:,1), labelsXY(:,2), corners(:,3), compose('%.0f',corners(:,4)), 'FontSize',12, 'FontWeight','bold', 'HorizontalAlignment','center');
	stepLines = {'The numbers say which corner at one time is which corner at the next'};
elseif stage==4
	sideColors = lines(4);
	for ith_side = 1:stepIndex
		fcn_INTERNAL_fillFacet(demoAxes, sceneData.Sides(ith_side,:), sideColors(ith_side,:), sprintf('Side %.0f',ith_side));
	end
	stepLines = {sprintf('Side %.0f: the edge from corner %.0f to corner %.0f', stepIndex, sceneData.Sides(stepIndex,4), sceneData.Sides(stepIndex,8))};
end

% The triangles, colored one by one, then in one color behind what comes next
if stage>=5 && stage<=7
	numSurfels = size(sceneData.Surfels,1);
	if stage==5
		faceColors = lines(numSurfels);
	else
		faceColors = repmat(wallColor,numSurfels,1);
	end
	patch(demoAxes, 'Vertices',reshape(sceneData.Surfels',3,[])', 'Faces',reshape(1:3*numSurfels,3,[])', ...
		'FaceVertexCData',faceColors, 'FaceColor','flat', 'FaceAlpha',0.35, 'DisplayName','The wall in x, y and time');
end
if stage==6
	dense = sceneData.DenseVertices;
	plot3(demoAxes, dense(:,1), dense(:,2), dense(:,3), '.', 'Color',[0 0.6 0], 'MarkerSize',18, 'DisplayName','Corners, given and added');
elseif stage==7
	route = sceneData.Route;
	plot3(demoAxes, route(:,1), route(:,2), route(:,3), 'k-o', 'LineWidth',3, 'MarkerFaceColor','r', 'DisplayName','The route');
end

if stage~=8
	legend(demoAxes); % fcn_Timespace_demoPanels places it under the plot, centered
end
end % Ends fcn_INTERNAL_drawScene

%% fcn_INTERNAL_fillWall
function fcn_INTERNAL_fillWall(demoAxes, sceneData, thisTime, faceColor, faceAlpha, displayName)
% The wall from above at a time: its corners move in straight lines
atStart = sceneData.Vertices(1:4,1:2);
atEnd = sceneData.Vertices(5:8,1:2);
cornersXY = atStart + (atEnd-atStart)*thisTime/10;
patch(demoAxes, cornersXY(:,1), cornersXY(:,2), faceColor, 'FaceAlpha',faceAlpha, 'LineWidth',1.5, 'DisplayName',displayName);
end % Ends fcn_INTERNAL_fillWall

%% fcn_INTERNAL_fillFacet
function fcn_INTERNAL_fillFacet(demoAxes, facet, faceColor, displayName)
% One face of the shape: every 4 numbers are a corner's x, y, time and number
patch(demoAxes, facet(1:4:end), facet(2:4:end), facet(3:4:end), faceColor, 'FaceAlpha',0.4, 'LineWidth',1.5, 'DisplayName',displayName);
end % Ends fcn_INTERNAL_fillFacet
