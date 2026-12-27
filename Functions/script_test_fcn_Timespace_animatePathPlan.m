% script_test_fcn_Timespace_animatePathPlan.m
% tests fcn_Timespace_animatePathPlan.m
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2025_08_25 by K. Hayes, kxh1031@psu.edu
% - first write of script, in BoundedAStar
%
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In BoundedAStar: plans a route, and counts the pictures of the GIF, which
%   % goes to a temporary folder
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here with the function. The route is given, not planned, so no
%   % planner is needed

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Set up the workspace
close all

%% Code demos start here
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%   _____                              ____   __    _____          _
%  |  __ \                            / __ \ / _|  / ____|        | |
%  | |  | | ___ _ __ ___   ___  ___  | |  | | |_  | |     ___   __| | ___
%  | |  | |/ _ \ '_ ` _ \ / _ \/ __| | |  | |  _| | |    / _ \ / _` |/ _ \
%  | |__| |  __/ | | | | | (_) \__ \ | |__| | |   | |___| (_) | (_| |  __/
%  |_____/ \___|_| |_| |_|\___/|___/  \____/|_|    \_____\___/ \__,_|\___|
%
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Demos%20Of%20Code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 1

close all;
fprintf(1,'Figure: 1XXXXXX: DEMO cases\n');

%% DEMO case: Animate a route past a moving wall
figNum = 10001;
titleString = sprintf('DEMO case: Animate a route past a moving wall');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The wall, one row per corner per time: x, y, time and corner number. It
% moves by 2 in y from time 0 to time 10
clear timeSpacePolytopes
timeSpacePolytopes(1).vertices = [4 0 0 1; 5 0 0 2; 5 4 0 3; 4 4 0 4; 4 2 10 1; 5 2 10 2; 5 6 10 3; 4 6 10 4];

% The route goes over the top of the wall: x, y and time, with a point added
% for each picture, 2 apart in time
start  = [0 3 0];
finish = [9 3 10];
route = [start; 4 6 5; finish];
routeDense = fcn_Timespace_interpolateRouteInTime(route, 2);

% For automatic testing only: the GIF file goes to a temporary folder
fileName = [tempname '.gif'];

% The call, exactly as you would type it:
%   start, finish      - the first and last point of the route
%   timeSpacePolytopes - the moving obstacles, defined above
%   routeDense         - the route, one point per picture
%   2                  - the time from one picture to the next
%   [-1 10], [-1 8]    - the limits of the plot, in x and in y
%   FileName           - the GIF file to write
%   FigNum             - the figure to draw in (omit it to draw out of sight)
fcn_Timespace_animatePathPlan(start, finish, timeSpacePolytopes, routeDense, 2, [-1 10], [-1 8], FileName=fileName, FigNum=figNum);

% For automatic testing only: check the results
% Check variable sizes: one picture per point, each shown for 0.2 s
info = imfinfo(fileName);
assert(isequal(size(routeDense,1),length(info)));
assert(all([info.DelayTime]==20));

% Make sure plot opened up, and that the last picture has the wall where it
% ends
figHandle = findall(groot,'Type','figure','Number',figNum);
wallPlotted = findall(figHandle,'Type','patch');
assert(isequal(wallPlotted.Vertices,[4 2; 5 2; 5 6; 4 6]));

%% Check assertions for basic path operations and function testing
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                              _   _                 
%      /\                     | | (_)                
%     /  \   ___ ___  ___ _ __| |_ _  ___  _ __  ___ 
%    / /\ \ / __/ __|/ _ \ '__| __| |/ _ \| '_ \/ __|
%   / ____ \\__ \__ \  __/ |  | |_| | (_) | | | \__ \
%  /_/    \_\___/___/\___|_|   \__|_|\___/|_| |_|___/
%                                                    
%                                                    
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Assertions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 2

close all;
fprintf(1,'Figure: 2XXXXXX: TEST cases\n');

%% TEST case: Each picture shows the vehicle and the wall at its time
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: Each picture shows the vehicle and the wall at its time\n',figNum);
wall = struct('vertices',[4 0 0 1; 5 0 0 2; 5 4 0 3; 4 4 0 4; 4 2 10 1; 5 2 10 2; 5 6 10 3; 4 6 10 4]);
route = [0 3 0; 4 7 6; 9 3 10];
for ith_point = 1:3
    % A route that ends at this point leaves its picture in the figure
    fcn_Timespace_animatePathPlan(route(1,:), route(3,:), wall, route(1:ith_point,:), 2, [-1 10], [-1 8], FileName=[tempname '.gif'], FigNum=figNum);
    figHandle = findall(groot,'Type','figure','Number',figNum);
    wallPlotted = findall(figHandle,'Type','patch');
    vehiclePlotted = findall(figHandle,'Type','line','Marker','x','Color','k');
    assert(max(abs(wallPlotted.Vertices(:,2)-([0;0;4;4]+0.2*route(ith_point,3))))<1e-12);
    assert(isequal([vehiclePlotted.XData vehiclePlotted.YData],route(ith_point,1:2)));
end
close(figHandle);

%% TEST case: Drawn out of sight, the pictures are complete and differ
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: Drawn out of sight, the pictures are complete and differ\n',figNum);
wall = struct('vertices',[4 0 0 1; 5 0 0 2; 5 4 0 3; 4 4 0 4; 4 2 10 1; 5 2 10 2; 5 6 10 3; 4 6 10 4]);
route = [0 3 0; 4 7 6; 9 3 10];
fileName = fcn_Timespace_animatePathPlan(route(1,:), route(3,:), wall, route, 2, [-1 10], [-1 8], FileName=[tempname '.gif']);
[pictures,colorMap] = imread(fileName,'Frames','all');
assert(isequal(3,size(pictures,4)) && ~isempty(colorMap));
assert(~isequal(pictures(:,:,1,1),pictures(:,:,1,2)) && ~isequal(pictures(:,:,1,2),pictures(:,:,1,3)));
assert(isempty(findall(groot,'Type','figure'))); % its own figure is closed

%% TEST case: Without a file name, the file goes to the current folder
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: Without a file name, the file goes to the current folder\n',figNum);
wall = struct('vertices',[4 0 0 1; 5 0 0 2; 5 4 0 3; 4 4 0 4; 4 2 10 1; 5 2 10 2; 5 6 10 3; 4 6 10 4]);
route = [0 3 0; 4 7 6; 9 3 10];
testFolder = tempname; mkdir(testFolder); oldFolder = cd(testFolder);
goBack = onCleanup(@() cd(oldFolder));
fileName = fcn_Timespace_animatePathPlan(route(1,:), route(3,:), wall, route, 2, [-1 10], [-1 8], -1);
assert(strcmp(fileName,fullfile(pwd,'timespace_animation.gif')) && isfile(fileName));

% A file that is there already is replaced only when asked
errorID = 'no error';
try
    fcn_Timespace_animatePathPlan(route(1,:), route(3,:), wall, route(1:2,:), 2, [-1 10], [-1 8]);
catch ME
    errorID = ME.identifier;
end
assert(strcmp(errorID,'Timespace:animatePathPlan:fileExists'));
assert(isequal(3,length(imfinfo(fileName))));
fcn_Timespace_animatePathPlan(route(1,:), route(3,:), wall, route(1:2,:), 2, [-1 10], [-1 8], Overwrite=true);
assert(isequal(2,length(imfinfo(fileName))));
clear goBack % back to the folder from before

%% TEST case: Obstacles with only dense_vertices, and outside their times
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: Obstacles with only dense_vertices, and outside their times\n',figNum);
wall = struct('vertices',[4 0 0 1; 5 0 0 2; 5 4 0 3; 4 4 0 4; 4 2 10 1; 5 2 10 2; 5 6 10 3; 4 6 10 4]);
onlyDense = struct('dense_vertices',wall.vertices);
fcn_Timespace_animatePathPlan([0 3 0], [9 3 12], onlyDense, [0 3 0; 4 7 5], 2, [-1 10], [-1 8], FileName=[tempname '.gif'], FigNum=figNum);
figHandle = findall(groot,'Type','figure','Number',figNum);
wallPlotted = findall(figHandle,'Type','patch');
assert(isequal(wallPlotted.Vertices(:,2),[1;1;5;5]));
% At time 12 the wall, known to time 10, is not drawn
fcn_Timespace_animatePathPlan([0 3 0], [9 3 12], onlyDense, [0 3 0; 9 3 12], 2, [-1 10], [-1 8], FileName=[tempname '.gif'], FigNum=figNum);
wallPlotted = findall(figHandle,'Type','patch');
assert(isempty(wallPlotted) || isempty(wallPlotted.Vertices));
close(figHandle);

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: Wrong inputs are errors, each with its own ID\n',figNum);
wall = struct('vertices',[4 0 0 1; 5 0 0 2; 5 4 0 3; 4 4 0 4; 4 2 10 1; 5 2 10 2; 5 6 10 3; 4 6 10 4]);
route = [0 3 0; 4 7 6; 9 3 10];
badCases = {
    {[0 0], [9 3 10], wall, route, 2, [0 1], [0 1]},                 'Timespace:animatePathPlan:badPoint';
    {[0 3 0], [9 3 10], struct, route, 2, [0 1], [0 1]},             'Timespace:animatePathPlan:badPolytopes';
    {[0 3 0], [9 3 10], wall, [], 2, [0 1], [0 1]},                  'Timespace:animatePathPlan:badRoute';
    {[0 3 0], [9 3 10], wall, route, 0, [0 1], [0 1]},               'Timespace:animatePathPlan:badTimeStep';
    {[0 3 0], [9 3 10], wall, route, 2, [1 0], [0 1]},               'Timespace:animatePathPlan:badLimits';
    {[0 3 0], [9 3 10], wall, route, 2, [0 1], [0 1], 3, 'FigNum',3},'Timespace:animatePathPlan:badOption'};
for ith_case = 1:size(badCases,1)
    errorID = 'no error';
    try
        fcn_Timespace_animatePathPlan(badCases{ith_case,1}{:});
    catch ME
        errorID = ME.identifier;
    end
    assert(strcmp(errorID, badCases{ith_case,2}), 'case %.0f: %s', ith_case, errorID);
end

%% Fast Mode Tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  ______        _     __  __           _        _______        _
% |  ____|      | |   |  \/  |         | |      |__   __|      | |
% | |__ __ _ ___| |_  | \  / | ___   __| | ___     | | ___  ___| |_ ___
% |  __/ _` / __| __| | |\/| |/ _ \ / _` |/ _ \    | |/ _ \/ __| __/ __|
% | | | (_| \__ \ |_  | |  | | (_) | (_| |  __/    | |  __/\__ \ |_\__ \
% |_|  \__,_|___/\__| |_|  |_|\___/ \__,_|\___|    |_|\___||___/\__|___/
%
%
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Fast%20Mode%20Tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 8

close all;
fprintf(1,'Figure: 8XXXXXX: FAST mode cases\n');

% (no speed comparison: drawing and writing the pictures takes nearly all of
% the time. Fast mode itself is in test case 20003)

%% BUG cases
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  ____  _    _  _____
% |  _ \| |  | |/ ____|
% | |_) | |  | | |  __    ___ __ _ ___  ___  ___
% |  _ <| |  | | | |_ |  / __/ _` / __|/ _ \/ __|
% | |_) | |__| | |__| | | (_| (_| \__ \  __/\__ \
% |____/ \____/ \_____|  \___\__,_|___/\___||___/
%
% See: http://patorjk.com/software/taag/#p=display&v=0&f=Big&t=BUG%20cases
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% All bug case figures start with the number 9

%% BUG case B007: other figures stay open
figNum = 90007;
fprintf(1,'Figure %.0f: BUG case B007: other figures stay open\n',figNum);

% The function closed every open figure
wall = struct('vertices',[4 0 0 1; 5 0 0 2; 5 4 0 3; 4 4 0 4; 4 2 10 1; 5 2 10 2; 5 6 10 3; 4 6 10 4]);
wall.dense_vertices = wall.vertices;
testFolder = tempname; mkdir(testFolder); oldFolder = cd(testFolder);
goBack = onCleanup(@() cd(oldFolder));
otherFigure = figure(figNum);
fcn_Timespace_animatePathPlan([0 3 0], [9 3 10], wall, [0 3 0; 9 3 10], 2, [-1 10], [-1 8]);
assert(isvalid(otherFigure), 'the other figure was closed');
close(otherFigure);
clear goBack

%% BUG case B008: a route time that is not a time of the obstacles
figNum = 90008;
fprintf(1,'Figure %.0f: BUG case B008: a route time that is not a time of the obstacles\n',figNum);

% The function stopped with an error unless the obstacles had corners at
% every time of the route. The route here has a corner at time 5; the wall
% was given points at times 0, 2, 4, 6, 8 and 10
wall = struct('vertices',[4 0 0 1; 5 0 0 2; 5 4 0 3; 4 4 0 4; 4 2 10 1; 5 2 10 2; 5 6 10 3; 4 6 10 4]);
[~, wall] = fcn_Timespace_interpolatePolytopesInTime(wall, 2);
testFolder = tempname; mkdir(testFolder); oldFolder = cd(testFolder);
goBack = onCleanup(@() cd(oldFolder));
routeDense = fcn_Timespace_interpolateRouteInTime([0 3 0; 4 6 5; 9 3 10], 2);
fcn_Timespace_animatePathPlan([0 3 0], [9 3 10], wall, routeDense, 2, [-1 10], [-1 8]);
assert(isequal(size(routeDense,1),length(imfinfo('timespace_animation.gif'))));
clear goBack

%% Fail conditions
if 1==0

    %% Fails because there is no time step
    fcn_Timespace_animatePathPlan([0 3 0], [9 3 10], wall, routeDense, [], [-1 10], [-1 8]);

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
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

