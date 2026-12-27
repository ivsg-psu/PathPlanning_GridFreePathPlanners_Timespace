% script_test_fcn_Timespace_interpolateRouteSpatially.m
% tests fcn_Timespace_interpolateRouteSpatially.m
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2024_01 by S. Harnett
% - first write of script
%
% 2025_08_11 by K. Hayes, kxh1031@psu.edu
% - copied example into new script, updated formatting, moved plotting into
%   % the function
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here with the function from BoundedAStar, with cases that check
%   % values, not only sizes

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

%% DEMO case: Add points along a route
figNum = 10001;
titleString = sprintf('DEMO case: Add points along a route');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% The route: one row per point, in order: x and y
route = [0 0; 1 0; 1 1; 5 4; 10 4; 4 6; 2 4; 10 10];

% The call, exactly as you would type it:
%   route  - the points of the route, defined above
%   0.25   - the distance wanted between neighboring points
%   FigNum - the figure to plot into (omit it for no plot)
routeDense = fcn_Timespace_interpolateRouteSpatially(route, 0.25, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% Check variable types
assert(isnumeric(routeDense));

% Check variable sizes
assert(isequal(2,size(routeDense,2)));
assert(size(routeDense,1)>size(route,1));

% Check variable values: every given point is still there, in order, and the
% route is as long as before
[isThere, whereInDense] = ismember(route, routeDense, 'rows');
assert(all(isThere) && issorted(whereInDense));
assert(abs(sum(vecnorm(diff(routeDense),2,2))-sum(vecnorm(diff(route),2,2)))<1e-9);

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

%% TEST case: A route with known points
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: A route with known points\n',figNum);
% Two pieces, along x and then along y; the spacing divides both
routeDense = fcn_Timespace_interpolateRouteSpatially([0 0; 2 0; 2 1], 0.5);
assert(max(abs(routeDense-[0 0; 0.5 0; 1 0; 1.5 0; 2 0; 2 0.5; 2 1]),[],'all')<1e-12);

%% TEST case: More columns are allowed, and the same point twice in a row is used once
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: More columns are allowed, and the same point twice in a row is used once\n',figNum);
routeDense = fcn_Timespace_interpolateRouteSpatially([0 0; 2 0; 2 1], 0.5);
withNumbers = [0 0 1; 2 0 2; 2 0 3; 2 1 4];
assert(isequal(routeDense,fcn_Timespace_interpolateRouteSpatially(withNumbers, 0.5)));
assert(isequal([3 4],fcn_Timespace_interpolateRouteSpatially([3 4], 0.5))); % one point

%% TEST case: The figure number by position and by name
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: The figure number by position and by name\n',figNum);
routeDense = fcn_Timespace_interpolateRouteSpatially([0 0; 2 0; 2 1], 0.5);
assert(isequal(fcn_Timespace_interpolateRouteSpatially([0 0; 2 0; 2 1], 0.5, -1), ...
    fcn_Timespace_interpolateRouteSpatially([0 0; 2 0; 2 1], 0.5, FigNum=-1), routeDense));

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: Wrong inputs are errors, each with its own ID\n',figNum);
badCases = {
    {'abc', 1},                        'Timespace:interpolateRouteSpatially:badRoute';
    {[1; 2], 1},                       'Timespace:interpolateRouteSpatially:badRoute';
    {[0 0; Inf 1], 1},                 'Timespace:interpolateRouteSpatially:badRoute';
    {[0 0; 1 1], 0},                   'Timespace:interpolateRouteSpatially:badSpacing';
    {[0 0; 1 1], 1, 3, 'FigNum', 3},   'Timespace:interpolateRouteSpatially:badOption'};
for ith_case = 1:size(badCases,1)
    errorID = 'no error';
    try
        fcn_Timespace_interpolateRouteSpatially(badCases{ith_case,1}{:});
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
route = [0 0; 3 4; 3 8];
routeDense = fcn_Timespace_interpolateRouteSpatially(route, 1, FigNum=-1);
assert(isequal(10,size(routeDense,1)));

% Make sure plot did NOT open up
assert(isempty(findall(groot,'Type','figure')));

%% Compare speeds of normal mode, checks off by environment variable, and fast mode
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);

route = [0 0; 3 4; 3 8];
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
    routeDense = fcn_Timespace_interpolateRouteSpatially(route, 1, FigNum=[]);
end
slow_method = toc;

% Fast mode, FigNum=-1
waitbar(1/3, progressBar, 'Timing fast mode...');
tic;
for ith_test = 1:Niterations
    routeDense = fcn_Timespace_interpolateRouteSpatially(route, 1, FigNum=-1);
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
        routeDense = fcn_Timespace_interpolateRouteSpatially(route, 1, FigNum=[]);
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

%% BUG case B003: points no farther apart than asked, and the start is kept
figNum = 90003;
fprintf(1,'Figure %.0f: BUG case B003: points no farther apart than asked, and the start is kept\n',figNum);

% Each piece got one gap too few (0.45 apart here, where 0.25 was asked), and
% a first piece shorter than the spacing lost the start point
routeDense = fcn_Timespace_interpolateRouteSpatially([0 0; 0.1 0; 1 0], 0.25);
assert(isequal([0 0],routeDense(1,:)), 'the route starts at %g', routeDense(1,1));
largestGap = max(vecnorm(diff(routeDense),2,2));
assert(largestGap<=0.25+1e-9, 'points are %g apart', largestGap);

%% BUG case B004: a route may pass a point twice
figNum = 90004;
fprintf(1,'Figure %.0f: BUG case B004: a route may pass a point twice\n',figNum);

% Every point was kept only once, so a closed route did not close
routeDense = fcn_Timespace_interpolateRouteSpatially([0 0; 1 0; 1 1; 0 0], 0.25);
assert(isequal([0 0],routeDense(end,:)), 'the route ends at %g %g', routeDense(end,:));

%% Fail conditions
if 1==0

    %% Fails because the spacing is 0
    fcn_Timespace_interpolateRouteSpatially([0 0; 1 1], 0);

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

