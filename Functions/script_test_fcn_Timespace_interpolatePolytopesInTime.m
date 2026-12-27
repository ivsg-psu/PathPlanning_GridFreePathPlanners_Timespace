% script_test_fcn_Timespace_interpolatePolytopesInTime.m
% tests fcn_Timespace_interpolatePolytopesInTime.m
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2025_08_13 by K. Hayes, kxh1031@psu.edu
% - initial write of script, in BoundedAStar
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

%% DEMO case: More corners on a moving wall
figNum = 10001;
titleString = sprintf('DEMO case: More corners on a moving wall');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% The wall, one row per corner per time: x, y, time and corner number. It
% moves by 2 in y from time 0 to time 10
clear timeSpacePolytopes
timeSpacePolytopes(1).vertices = [4 0 0 1; 5 0 0 2; 5 4 0 3; 4 4 0 4; 4 2 10 1; 5 2 10 2; 5 6 10 3; 4 6 10 4];

% Its faces, needed only for the plot
timeSpacePolytopes = fcn_Timespace_makeFacetsFromVerts(timeSpacePolytopes);

% The call, exactly as you would type it:
%   timeSpacePolytopes - the moving obstacles, defined above
%   5                  - the time step: corners at times 0, 5 and 10
%   FigNum             - the figure to plot into (omit it for no plot)
[denseVertices, timeSpacePolytopes] = fcn_Timespace_interpolatePolytopesInTime(timeSpacePolytopes, 5, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% Check variable types
assert(isnumeric(denseVertices));
assert(isstruct(timeSpacePolytopes));

% Check variable sizes: 4 corners at 3 times
assert(isequal(size(denseVertices),[12 4]));

% Check variable values: halfway in time, the wall is halfway along
atTimeFive = sortrows(denseVertices(denseVertices(:,3)==5,:),4);
assert(isequal(atTimeFive,[4 1 5 1; 5 1 5 2; 5 5 5 3; 4 5 5 4]));
assert(isequal(timeSpacePolytopes.dense_vertices,denseVertices));

% Make sure plot opened up, with the given and the added corners
assert(isequal(2,length(findall(figHandle,'Type','line'))));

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

% The file holds what the function gave in BoundedAStar (Data/README_DATA.md):
% a map of 10 obstacles, a wall, a triangle at three times, and the wall with
% a time step that does not divide its time
baseline = load('baseline_BoundedAStar_2026_12_26.mat');
results = baseline.results;
[denseVertices, withDense] = fcn_Timespace_interpolatePolytopesInTime(results.facetsMap, 5);
assert(isequal(results.denseMap,denseVertices) && isequal(results.denseMapPoly,withDense));
[denseVertices, withDense] = fcn_Timespace_interpolatePolytopesInTime(results.facetsWall, 2);
assert(isequal(results.denseWall,denseVertices) && isequal(results.denseWallPoly,withDense));
[denseVertices, withDense] = fcn_Timespace_interpolatePolytopesInTime(results.facetsTriangle, 0.5);
assert(isequal(results.denseTriangle,denseVertices) && isequal(results.denseTrianglePoly,withDense));
[denseVertices, withDense] = fcn_Timespace_interpolatePolytopesInTime(results.facetsWall, 3);
assert(isequal(results.denseWallUneven,denseVertices) && isequal(results.denseWallUnevenPoly,withDense));

%% TEST case: Every corner at every time, once, when the times are not round
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: Every corner at every time, once, when the times are not round\n',figNum);
vertices = [0 0 0.1 1; 1 0 0.1 2; 0 1 0.1 3; 1/3 0.2 0.8 1; 4/3 0.2 0.8 2; 1/3 1.2 0.8 3; 5 1 1.9 1; 6 1 1.9 2; 5 2 1.9 3];
denseVertices = fcn_Timespace_interpolatePolytopesInTime(struct('vertices',vertices), 0.1);
for thisNumber = 1:3
    times = sort(denseVertices(denseVertices(:,4)==thisNumber,3));
    assert(isequal(19,length(times)));
    assert(min(diff(times))>0.099 && max(diff(times))<0.101);
end

%% TEST case: The figure number by position and by name
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: The figure number by position and by name\n',figNum);
baseline = load('baseline_BoundedAStar_2026_12_26.mat');
results = baseline.results;
wall = baseline.results.facetsWall;
assert(isequal(fcn_Timespace_interpolatePolytopesInTime(wall, 2, -1), ...
    fcn_Timespace_interpolatePolytopesInTime(wall, 2, FigNum=-1), results.denseWall));

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: Wrong inputs are errors, each with its own ID\n',figNum);
wall = struct('vertices',[4 0 0 1; 5 0 0 2; 5 4 0 3; 4 4 0 4; 4 2 10 1; 5 2 10 2; 5 6 10 3; 4 6 10 4]);
badCases = {
    {[1 2 3], 1},                                    'Timespace:interpolatePolytopesInTime:badPolytopes';
    {struct('vertices',[0 0 0; 1 1 1]), 1},          'Timespace:interpolatePolytopesInTime:badPolytopes';
    {struct('vertices',[0 0 0 1; 1 1 0 2]), 1},      'Timespace:interpolatePolytopesInTime:badPolytopes'; % one time only
    {wall, 0},                                       'Timespace:interpolatePolytopesInTime:badTimeStep';
    {wall, -1},                                      'Timespace:interpolatePolytopesInTime:badTimeStep';
    {wall, 1, 3, 'FigNum', 3},                       'Timespace:interpolatePolytopesInTime:badOption'};
for ith_case = 1:size(badCases,1)
    errorID = 'no error';
    try
        fcn_Timespace_interpolatePolytopesInTime(badCases{ith_case,1}{:});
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
wall = struct('vertices',[4 0 0 1; 5 0 0 2; 5 4 0 3; 4 4 0 4; 4 2 10 1; 5 2 10 2; 5 6 10 3; 4 6 10 4]);
denseVertices = fcn_Timespace_interpolatePolytopesInTime(wall, 2.5, FigNum=-1);
assert(isequal(size(denseVertices),[20 4]));

% Make sure plot did NOT open up
assert(isempty(findall(groot,'Type','figure')));

%% Compare speeds of normal mode, checks off by environment variable, and fast mode
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);

wall = struct('vertices',[4 0 0 1; 5 0 0 2; 5 4 0 3; 4 4 0 4; 4 2 10 1; 5 2 10 2; 5 6 10 3; 4 6 10 4]);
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
    denseVertices = fcn_Timespace_interpolatePolytopesInTime(wall, 2.5, FigNum=[]);
end
slow_method = toc;

% Fast mode, FigNum=-1
waitbar(1/3, progressBar, 'Timing fast mode...');
tic;
for ith_test = 1:Niterations
    denseVertices = fcn_Timespace_interpolatePolytopesInTime(wall, 2.5, FigNum=-1);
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
        denseVertices = fcn_Timespace_interpolatePolytopesInTime(wall, 2.5, FigNum=[]);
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

%% BUG
% (none yet)

%% Fail conditions
if 1==0

    %% Fails because the time step is 0
    fcn_Timespace_interpolatePolytopesInTime(wall, 0);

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

