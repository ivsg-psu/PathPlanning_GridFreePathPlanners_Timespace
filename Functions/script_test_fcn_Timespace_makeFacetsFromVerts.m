% script_test_fcn_Timespace_makeFacetsFromVerts.m
% tests fcn_Timespace_makeFacetsFromVerts.m
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2025_08_14 by K. Hayes, kxh1031@psu.edu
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

%% DEMO case: The faces of a moving triangle
figNum = 10001;
titleString = sprintf('DEMO case: The faces of a moving triangle');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% The triangle, one row per corner per time: x, y, time and corner number.
% It moves by 3 in x from time 0 to time 10
clear timeSpacePolytopes
timeSpacePolytopes(1).vertices = [0 0 0 1; 2 0 0 2; 1 1 0 3; 3 0 10 1; 5 0 10 2; 4 1 10 3];

% The call, exactly as you would type it:
%   timeSpacePolytopes - the moving obstacles, defined above
%   FigNum             - the figure to plot into (omit it for no plot)
timeSpacePolytopes = fcn_Timespace_makeFacetsFromVerts(timeSpacePolytopes, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% Check variable types
assert(isstruct(timeSpacePolytopes));

% Check variable sizes: 2 times, 3 edges
assert(isequal(size(timeSpacePolytopes.flats),[2 12]));
assert(isequal(size(timeSpacePolytopes.sides),[3 16]));

% Check variable values: the triangle at time 0 and at time 10, and the side
% made by the edge from corner 3 back to corner 1
assert(isequal(timeSpacePolytopes.flats,[0 0 0 1 2 0 0 2 1 1 0 3; 3 0 10 1 5 0 10 2 4 1 10 3]));
assert(isequal(timeSpacePolytopes.sides(3,:),[1 1 0 3 0 0 0 1 3 0 10 1 4 1 10 3]));

% Make sure plot opened up, with 2 triangles for the flats and 6 for the sides
trianglesPlotted = findall(figHandle,'Type','patch');
assert(isequal(size(trianglesPlotted.Faces,1),8));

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
% for a map of 10 obstacles, for a wall, and for a triangle at three times
baseline = load('baseline_BoundedAStar_2026_12_26.mat');
assert(isequal(baseline.results.facetsMap, fcn_Timespace_makeFacetsFromVerts(baseline.results.polyMoved)));
for thisResult = {baseline.results.facetsWall, baseline.results.facetsTriangle}
    onlyVertices = rmfield(thisResult{1},{'flats','sides'});
    assert(isequal(thisResult{1}, fcn_Timespace_makeFacetsFromVerts(onlyVertices)));
end

%% TEST case: The figure number by position and by name
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: The figure number by position and by name\n',figNum);
triangle = struct('vertices',[0 0 0 1; 2 0 0 2; 1 1 0 3; 3 0 10 1; 5 0 10 2; 4 1 10 3]);
assert(isequal(fcn_Timespace_makeFacetsFromVerts(triangle, -1), ...
    fcn_Timespace_makeFacetsFromVerts(triangle, FigNum=-1), fcn_Timespace_makeFacetsFromVerts(triangle)));

%% TEST case: Plotting leaves the caller's random numbers alone
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: Plotting leaves the caller''s random numbers alone\n',figNum);
triangle = struct('vertices',[0 0 0 1; 2 0 0 2; 1 1 0 3; 3 0 10 1; 5 0 10 2; 4 1 10 3]);
rng(4); expected = rand;
rng(4); fcn_Timespace_makeFacetsFromVerts(triangle, FigNum=figNum);
assert(isequal(expected,rand));
close(findall(groot,'Type','figure','Number',figNum));

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: Wrong inputs are errors, each with its own ID\n',figNum);
triangle = struct('vertices',[0 0 0 1; 2 0 0 2; 1 1 0 3; 3 0 10 1; 5 0 10 2; 4 1 10 3]);
badCases = {
    {[1 2 3]},                                                  'Timespace:makeFacetsFromVerts:badPolytopes';
    {struct('vertices',[0 0 0; 1 1 1])},                        'Timespace:makeFacetsFromVerts:badPolytopes';
    {struct('vertices',[0 0 0 1; 1 0 0 2; 0 0 5 1])},           'Timespace:makeFacetsFromVerts:missingCorner'; % corner 2 at time 5
    {struct('vertices',[0 0 0 1; 1 0 0 1; 0 0 5 1; 1 0 5 2])},  'Timespace:makeFacetsFromVerts:missingCorner'; % corner 1 twice
    {triangle, 3, 'FigNum', 3},                                 'Timespace:makeFacetsFromVerts:badOption'};
for ith_case = 1:size(badCases,1)
    errorID = 'no error';
    try
        fcn_Timespace_makeFacetsFromVerts(badCases{ith_case,1}{:});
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
triangle = struct('vertices',[0 0 0 1; 2 0 0 2; 1 1 0 3; 3 0 10 1; 5 0 10 2; 4 1 10 3]);
withFacets = fcn_Timespace_makeFacetsFromVerts(triangle, FigNum=-1);
assert(isequal(size(withFacets.sides),[3 16]));

% Make sure plot did NOT open up
assert(isempty(findall(groot,'Type','figure')));

%% Compare speeds of normal mode, checks off by environment variable, and fast mode
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);

triangle = struct('vertices',[0 0 0 1; 2 0 0 2; 1 1 0 3; 3 0 10 1; 5 0 10 2; 4 1 10 3]);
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
    withFacets = fcn_Timespace_makeFacetsFromVerts(triangle, FigNum=[]);
end
slow_method = toc;

% Fast mode, FigNum=-1
waitbar(1/3, progressBar, 'Timing fast mode...');
tic;
for ith_test = 1:Niterations
    withFacets = fcn_Timespace_makeFacetsFromVerts(triangle, FigNum=-1);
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
        withFacets = fcn_Timespace_makeFacetsFromVerts(triangle, FigNum=[]);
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

%% BUG case B006: the order of the rows does not matter
figNum = 90006;
fprintf(1,'Figure %.0f: BUG case B006: the order of the rows does not matter\n',figNum);

% A flat took its corners in the order of the rows, not of the corner
% numbers. With the rows in another order its outline crossed itself: this
% square of area 16 had area 0
square = [0 0 0 1; 4 0 0 2; 4 4 0 3; 0 4 0 4; 1 0 5 1; 5 0 5 2; 5 4 5 3; 1 4 5 4];
shuffled = square([1 3 2 4 8 6 7 5],:);
inOrder    = fcn_Timespace_makeFacetsFromVerts(struct('vertices',square));
notInOrder = fcn_Timespace_makeFacetsFromVerts(struct('vertices',shuffled));
assert(isequal(16, polyarea(inOrder.flats(1,1:4:end), inOrder.flats(1,2:4:end))));
assert(isequal(inOrder.flats, notInOrder.flats));
assert(isequal(inOrder.sides, notInOrder.sides));

%% Fail conditions
if 1==0

    %% Fails because corner 2 is missing at time 5
    fcn_Timespace_makeFacetsFromVerts(struct('vertices',[0 0 0 1; 1 0 0 2; 0 0 5 1]));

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

