% script_test_fcn_Timespace_interpolateRouteInTime.m
% tests fcn_Timespace_interpolateRouteInTime.m
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2025_08_13 by K. Hayes, kxh1031@psu.edu
% - first write of script, in BoundedAStar
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here with the function, and rewritten: cases that check values, not
%   % only sizes, and no need for MapGen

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

%% DEMO case: Add points to a route every second
figNum = 10001;
titleString = sprintf('DEMO case: Add points to a route every second');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% The route: one row per point: x, y and time
route = [1 0.5 0; 0.7 0.2 20; 0.5 3 40; 1.3 2 60];

% The call, exactly as you would type it:
%   route  - the points of the route, defined above
%   1      - the time step
%   FigNum - the figure to plot into (omit it for no plot)
routeDense = fcn_Timespace_interpolateRouteInTime(route, 1, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% Check variable types
assert(isnumeric(routeDense));

% Check variable sizes: times 0 to 60
assert(isequal(size(routeDense),[61 3]));

% Check variable values: the given points are still there, and halfway in
% time between two of them the route is halfway along
assert(isequal(routeDense(:,3),(0:60)'));
assert(max(abs(routeDense([1 21 41 61],:)-route),[],'all')<1e-12);
assert(max(abs(routeDense(31,:)-[0.6 1.6 30]))<1e-12);

% Make sure plot opened up
assert(~isempty(findobj(figHandle,'Type','axes')));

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

%% TEST case: The same results as before the move from BoundedAStar
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: The same results as before the move from BoundedAStar\n',figNum);

% The file holds what the function gave in BoundedAStar for the demo case's
% route (Data/README_DATA.md). With a time step of 7, the last point was
% missing then (B001); the points before it are the same
baseline = load('baseline_BoundedAStar_2026_12_26.mat');
route = [1 0.5 0; 0.7 0.2 20; 0.5 3 40; 1.3 2 60];
assert(isequal(baseline.results.routeInTime,       fcn_Timespace_interpolateRouteInTime(route, 1)));
assert(isequal(baseline.results.routeInTimeIDs,    fcn_Timespace_interpolateRouteInTime([route (1:4)'], 0.25)));
routeDense = fcn_Timespace_interpolateRouteInTime(route, 7);
assert(isequal(baseline.results.routeInTimeUneven, routeDense(1:size(baseline.results.routeInTimeUneven,1),:)));

%% TEST case: No time is there twice when the times are not round
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: No time is there twice when the times are not round\n',figNum);
routeDense = fcn_Timespace_interpolateRouteInTime([0 0 0.1; 1 0 0.8; 1 1 1.9], 0.1);
assert(isequal(19,size(routeDense,1)));
assert(min(diff(routeDense(:,3)))>0.099 && max(diff(routeDense(:,3)))<0.101);

%% TEST case: A route that waits in one place
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: A route that waits in one place\n',figNum);
routeDense = fcn_Timespace_interpolateRouteInTime([0 0 0; 2 2 2; 2 2 4; 0 2 6], 1);
assert(isequal(routeDense,[0 0 0; 1 1 1; 2 2 2; 2 2 3; 2 2 4; 1 2 5; 0 2 6]));

%% TEST case: The figure number by position and by name
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: The figure number by position and by name\n',figNum);
route = [1 0.5 0; 0.7 0.2 20; 0.5 3 40; 1.3 2 60];
baseline = load('baseline_BoundedAStar_2026_12_26.mat');
assert(isequal(fcn_Timespace_interpolateRouteInTime(route, 1, -1), ...
    fcn_Timespace_interpolateRouteInTime(route, 1, FigNum=-1), baseline.results.routeInTime));

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: Wrong inputs are errors, each with its own ID\n',figNum);
route = [1 0.5 0; 0.7 0.2 20; 0.5 3 40; 1.3 2 60];
badCases = {
    {'abc', 1},                    'Timespace:interpolateRouteInTime:badRoute';
    {[0 0; 1 1], 1},               'Timespace:interpolateRouteInTime:badRoute'; % no time
    {[0 0 0; 1 NaN 1], 1},         'Timespace:interpolateRouteInTime:badRoute';
    {route, 0},                    'Timespace:interpolateRouteInTime:badTimeStep';
    {route, [1 2]},                'Timespace:interpolateRouteInTime:badTimeStep';
    {route, 1, 3, 'FigNum', 3},    'Timespace:interpolateRouteInTime:badOption'};
for ith_case = 1:size(badCases,1)
    errorID = 'no error';
    try
        fcn_Timespace_interpolateRouteInTime(badCases{ith_case,1}{:});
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

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
route = [0 0 0; 4 0 4; 4 8 8];
routeDense = fcn_Timespace_interpolateRouteInTime(route, 2, FigNum=-1);
assert(isequal(routeDense,[0 0 0; 2 0 2; 4 0 4; 4 4 6; 4 8 8]));

% Make sure plot did NOT open up
assert(isempty(findall(groot,'Type','figure')));

%% Compare speeds of normal mode, checks off by environment variable, and fast mode
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);

route = [0 0 0; 4 0 4; 4 8 8];
Niterations = 100;


% A step that may take more than about 2 s says so first, in one line:
% what it does, and roughly how long. (Here it is quick; the pattern is
% what to copy.)
fprintf(1,'Timing %.0f calls in each of three modes (about 1 s)...\n', Niterations);

% A long loop shows its progress. A waitbar pops up even where other
% figures are hidden, so make it hidden when there is no desktop to show
% it on (matlab -batch, or Claude's MATLAB). Never use dialogs such as
% uiprogressdlg or uialert there: they stop with an error.
if usejava('desktop')
    waitbarVisible = 'on';
else
    waitbarVisible = 'off';
end
progressBar = waitbar(0, 'Timing normal mode...', 'Visible', waitbarVisible);

% Normal mode
tic;
for ith_test = 1:Niterations
    routeDense = fcn_Timespace_interpolateRouteInTime(route, 2, FigNum=[]);
end
slow_method = toc;

% Fast mode, FigNum=-1
waitbar(1/3, progressBar, 'Timing fast mode...');
tic;
for ith_test = 1:Niterations
    routeDense = fcn_Timespace_interpolateRouteInTime(route, 2, FigNum=-1);
end
fast_method = toc;
waitbar(2/3, progressBar, 'Timing with input checks off...');

% Input checks turned off by environment variable. The code reads these
% variables only when both are set. Save the user's settings and restore
% them afterward, even if a call errors.
old_check_inputs = getenv("MATLABFLAG_TIMESPACE_FLAG_CHECK_INPUTS");
old_do_debug     = getenv("MATLABFLAG_TIMESPACE_FLAG_DO_DEBUG");
setenv("MATLABFLAG_TIMESPACE_FLAG_CHECK_INPUTS","0");
setenv("MATLABFLAG_TIMESPACE_FLAG_DO_DEBUG","0");
try
    tic;
    for ith_test = 1:Niterations
        routeDense = fcn_Timespace_interpolateRouteInTime(route, 2, FigNum=[]);
    end
    env_method = toc;
catch ME
    setenv("MATLABFLAG_TIMESPACE_FLAG_CHECK_INPUTS",old_check_inputs);
    setenv("MATLABFLAG_TIMESPACE_FLAG_DO_DEBUG",old_do_debug);
    close(progressBar);
    rethrow(ME);
end
setenv("MATLABFLAG_TIMESPACE_FLAG_CHECK_INPUTS",old_check_inputs);
setenv("MATLABFLAG_TIMESPACE_FLAG_DO_DEBUG",old_do_debug);
close(progressBar); % the progress bar is done

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

% Plot results as bar chart
figure(373737);
clf;
hold on;

barLabels = {'Normal mode','Checks off (environment variable)','Fast mode (FigNum=-1)'};
X = categorical(barLabels);
X = reordercats(X,barLabels); % Forces bars to appear in this exact order, not alphabetized
Y = [slow_method env_method fast_method]*1000/Niterations;
bar(X,Y)
ylabel('Execution time (Milliseconds)')
fprintf(1,'Average time per call (ms): normal %.3f, checks off by environment variable %.3f, fast mode %.3f\n',Y(1),Y(2),Y(3));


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

%% BUG case B001: the route keeps its last point
figNum = 90001;
fprintf(1,'Figure %.0f: BUG case B001: the route keeps its last point\n',figNum);

% When the time step did not divide the last stretch, the route ended early:
% this one at time 9
routeDense = fcn_Timespace_interpolateRouteInTime([0 0 0; 10 0 10], 3);
assert(isequal(routeDense(end,:),[10 0 10]), 'the route ends at time %g', routeDense(end,3));
assert(isequal(routeDense(:,3),[0 3 6 9 10]'));

% A route of one point (a finish that stands still at one time) gave nothing
assert(isequal([3 4 5],fcn_Timespace_interpolateRouteInTime([3 4 5], 1)));

%% BUG case B002: two points at one time
figNum = 90002;
fprintf(1,'Figure %.0f: BUG case B002: two points at one time\n',figNum);

% With two points at one time, the whole route was put at its first point,
% without a message. A route cannot be in two places at once: an error now
errorID = 'no error';
try
    fcn_Timespace_interpolateRouteInTime([0 0 0; 5 0 5; 6 0 5; 10 0 10], 1);
catch ME
    errorID = ME.identifier;
end
assert(strcmp(errorID,'Timespace:interpolateRouteInTime:twoPlacesAtOneTime'), errorID);

% The same point twice is no contradiction: it is used once
routeDense = fcn_Timespace_interpolateRouteInTime([0 0 0; 5 0 5; 5 0 5; 10 0 10], 1);
assert(isequal(routeDense,[(0:10)' zeros(11,1) (0:10)']));

%% Fail conditions
if 1==0

    %% Fails because the route has no times
    fcn_Timespace_interpolateRouteInTime([0 0; 1 1], 1);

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

