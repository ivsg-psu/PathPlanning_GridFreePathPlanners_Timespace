% script_test_fcn_Timespace_makePolyhedraFromPolygons.m
% tests fcn_Timespace_makePolyhedraFromPolygons.m
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2025_08_15 by K. Hayes, kxh1031@psu.edu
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

%% DEMO case: Two obstacles that move
figNum = 10001;
titleString = sprintf('DEMO case: Two obstacles that move');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% The obstacles: the x and y of each one's corners, in order around it
clear polytopes
polytopes(1).xv = [0 2 1];
polytopes(1).yv = [0 0 1];
polytopes(2).xv = [4 6 6 4];
polytopes(2).yv = [0 0 2 2];

rng(1); % the motion is random: this gives the same one every time

% The call, exactly as you would type it:
%   polytopes - the obstacles, defined above
%   1         - the farthest an obstacle may move
%   10        - the time at which the motion ends
%   FigNum    - the figure to plot into (omit it for no plot)
timeSpacePolytopes = fcn_Timespace_makePolyhedraFromPolygons(polytopes, 1, 10, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% Check variable types
assert(isstruct(timeSpacePolytopes));

% Check variable sizes: each corner twice, with x, y, time and corner number
assert(isequal(size(timeSpacePolytopes),[1 2]));
assert(isequal(size(timeSpacePolytopes(1).vertices),[6 4]));
assert(isequal(size(timeSpacePolytopes(2).vertices),[8 4]));

% Check variable values: the first obstacle at time 0, then moved as a whole
vertices = timeSpacePolytopes(1).vertices;
assert(isequal(vertices(1:3,:),[0 0 0 1; 2 0 0 2; 1 1 0 3]));
assert(isequal(vertices(4:6,3:4),[10 1; 10 2; 10 3]));
translations = vertices(4:6,1:2)-vertices(1:3,1:2);
assert(max(abs(translations-translations(1,:)),[],'all')<1e-12);
assert(norm(translations(1,:))>0);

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

% The file holds a map of 10 obstacles and what the function gave in
% BoundedAStar (Data/README_DATA.md)
baseline = load('baseline_BoundedAStar_2026_12_26.mat');
rng(5);
assert(isequal(baseline.results.polyStill, fcn_Timespace_makePolyhedraFromPolygons(baseline.map, 0, 20)));

% Obstacles that move no farther than the limit move just as before. The
% others moved too far then (B005)
rng(0);
timeSpacePolytopes = fcn_Timespace_makePolyhedraFromPolygons(baseline.map, 0.15, 20);
numSame = 0;
for ith_polytope = 1:length(baseline.map)
    before = baseline.results.polyMoved(ith_polytope).vertices;
    if norm(before(end,1:2)-before(end/2,1:2))<=0.15
        assert(isequal(before, timeSpacePolytopes(ith_polytope).vertices));
        numSame = numSame+1;
    end
end
assert(numSame>=5);

%% TEST case: The figure number by position and by name
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: The figure number by position and by name\n',figNum);
square = struct('xv',[0 1 1 0],'yv',[0 0 1 1]);
rng(2); byPosition = fcn_Timespace_makePolyhedraFromPolygons(square, 1, 5, -1);
rng(2); byName     = fcn_Timespace_makePolyhedraFromPolygons(square, 1, 5, FigNum=-1);
rng(2); without    = fcn_Timespace_makePolyhedraFromPolygons(square, 1, 5);
assert(isequal(byPosition,byName,without));

% By position, a figure number opens that figure
fcn_Timespace_makePolyhedraFromPolygons(square, 1, 5, figNum);
figHandle = findall(groot,'Type','figure','Number',figNum);
assert(~isempty(findobj(figHandle,'Type','line')));
close(figHandle);

%% TEST case: A map with no obstacles
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: A map with no obstacles\n',figNum);
timeSpacePolytopes = fcn_Timespace_makePolyhedraFromPolygons(struct('xv',{},'yv',{}), 1, 5);
assert(isempty(timeSpacePolytopes) && isfield(timeSpacePolytopes,'vertices'));

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: Wrong inputs are errors, each with its own ID\n',figNum);
square = struct('xv',[0 1 1 0],'yv',[0 0 1 1]);
badCases = {
    {[1 2 3], 1, 5},                     'Timespace:makePolyhedraFromPolygons:badPolytopes';
    {struct('xv',1), 1, 5},              'Timespace:makePolyhedraFromPolygons:badPolytopes';
    {square, -1, 5},                     'Timespace:makePolyhedraFromPolygons:badDistance';
    {square, [1 2], 5},                  'Timespace:makePolyhedraFromPolygons:badDistance';
    {square, 1, 0},                      'Timespace:makePolyhedraFromPolygons:badTime';
    {square, 1, 5, 3, 'FigNum', 3},      'Timespace:makePolyhedraFromPolygons:badOption'};
for ith_case = 1:size(badCases,1)
    errorID = 'no error';
    try
        fcn_Timespace_makePolyhedraFromPolygons(badCases{ith_case,1}{:});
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
square = struct('xv',[0 1 1 0],'yv',[0 0 1 1]);
timeSpacePolytopes = fcn_Timespace_makePolyhedraFromPolygons(square, 0, 5, FigNum=-1);
assert(isequal(timeSpacePolytopes.vertices,[0 0 0 1; 1 0 0 2; 1 1 0 3; 0 1 0 4; 0 0 5 1; 1 0 5 2; 1 1 5 3; 0 1 5 4]));

% Make sure plot did NOT open up
assert(isempty(findall(groot,'Type','figure')));

%% Compare speeds of normal mode, checks off by environment variable, and fast mode
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);

square = struct('xv',[0 1 1 0],'yv',[0 0 1 1]);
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
    timeSpacePolytopes = fcn_Timespace_makePolyhedraFromPolygons(square, 1, 5, FigNum=[]);
end
slow_method = toc;

% Fast mode, FigNum=-1
waitbar(1/3, progressBar, 'Timing fast mode...');
tic;
for ith_test = 1:Niterations
    timeSpacePolytopes = fcn_Timespace_makePolyhedraFromPolygons(square, 1, 5, FigNum=-1);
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
        timeSpacePolytopes = fcn_Timespace_makePolyhedraFromPolygons(square, 1, 5, FigNum=[]);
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

%% BUG case B005: no obstacle moves farther than the limit
figNum = 90005;
fprintf(1,'Figure %.0f: BUG case B005: no obstacle moves farther than the limit\n',figNum);

% x and y were limited one at a time, so an obstacle could move 1.41 times
% the limit, and two obstacles could collide although the help said that
% they could not
square = struct('xv',[0 1 1 0],'yv',[0 0 1 1]);
rng(1);
distances = zeros(1000,1);
for ith_motion = 1:1000
    timeSpacePolytopes = fcn_Timespace_makePolyhedraFromPolygons(square, 2, 5);
    distances(ith_motion) = norm(timeSpacePolytopes.vertices(5,1:2)-timeSpacePolytopes.vertices(1,1:2));
end
assert(max(distances)<=2+1e-9, 'an obstacle moved %g, limit 2', max(distances));
assert(max(distances)>1.99); % and some come near the limit

%% Fail conditions
if 1==0

    %% Fails because the obstacles have no yv
    fcn_Timespace_makePolyhedraFromPolygons(struct('xv',[0 1 1]), 1, 5);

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

