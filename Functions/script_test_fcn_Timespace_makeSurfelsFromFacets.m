% script_test_fcn_Timespace_makeSurfelsFromFacets.m
% tests fcn_Timespace_makeSurfelsFromFacets.m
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

%% DEMO case: The triangles of a moving square
figNum = 10001;
titleString = sprintf('DEMO case: The triangles of a moving square');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% The square, one row per corner per time: x, y, time and corner number. It
% moves by 3 in x from time 0 to time 10
clear timeSpacePolytopes
timeSpacePolytopes(1).vertices = [0 0 0 1; 2 0 0 2; 2 2 0 3; 0 2 0 4; 3 0 10 1; 5 0 10 2; 5 2 10 3; 3 2 10 4];

% Its faces come first
timeSpacePolytopes = fcn_Timespace_makeFacetsFromVerts(timeSpacePolytopes);

% The call, exactly as you would type it:
%   timeSpacePolytopes - the moving obstacles, with their faces
%   FigNum             - the figure to plot into (omit it for no plot)
allSurfels = fcn_Timespace_makeSurfelsFromFacets(timeSpacePolytopes, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% Check variable types
assert(isnumeric(allSurfels));

% Check variable sizes: 2 triangles for each of 2 flats and 4 sides
assert(isequal(size(allSurfels),[12 9]));

% Check variable values: the triangles of each flat cover the square (area 4),
% and they are at one time
flatSurfels = allSurfels(1:4,:);
areas = abs((flatSurfels(:,4)-flatSurfels(:,1)).*(flatSurfels(:,8)-flatSurfels(:,2)) - ...
    (flatSurfels(:,7)-flatSurfels(:,1)).*(flatSurfels(:,5)-flatSurfels(:,2)))/2;
assert(abs(sum(areas(1:2))-4)<1e-12 && abs(sum(areas(3:4))-4)<1e-12);
assert(isequal(flatSurfels(:,[3 6 9]),[0 0 0; 0 0 0; 10 10 10; 10 10 10]));

% The first side, from corners 1 and 2, cut along its diagonal
assert(isequal(allSurfels(5:6,:),[0 0 0 2 0 0 5 0 10; 0 0 0 5 0 10 3 0 10]));

% Make sure plot opened up, with every triangle
trianglesPlotted = findall(figHandle,'Type','patch');
assert(isequal(size(trianglesPlotted.Faces,1),12));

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
assert(isequal(baseline.results.surfelsMap,      fcn_Timespace_makeSurfelsFromFacets(baseline.results.facetsMap)));
assert(isequal(baseline.results.surfelsWall,     fcn_Timespace_makeSurfelsFromFacets(baseline.results.facetsWall)));
assert(isequal(baseline.results.surfelsTriangle, fcn_Timespace_makeSurfelsFromFacets(baseline.results.facetsTriangle)));

%% TEST case: An obstacle with an inward corner
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: An obstacle with an inward corner\n',figNum);

% An L of area 3: triangles that covered its hull would have area 3.5
cornersXY = [0 0; 2 0; 2 1; 1 1; 1 2; 0 2];
vertices = [cornersXY zeros(6,1) (1:6)'; cornersXY 5*ones(6,1) (1:6)'];
withFacets = fcn_Timespace_makeFacetsFromVerts(struct('vertices',vertices));
allSurfels = fcn_Timespace_makeSurfelsFromFacets(withFacets);
flatSurfels = allSurfels(allSurfels(:,3)==0 & allSurfels(:,6)==0 & allSurfels(:,9)==0,:);
areas = abs((flatSurfels(:,4)-flatSurfels(:,1)).*(flatSurfels(:,8)-flatSurfels(:,2)) - ...
    (flatSurfels(:,7)-flatSurfels(:,1)).*(flatSurfels(:,5)-flatSurfels(:,2)))/2;
assert(abs(sum(areas)-3)<1e-12);

%% TEST case: The figure number by position and by name; no obstacles
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: The figure number by position and by name; no obstacles\n',figNum);
triangle = struct('vertices',[0 0 0 1; 2 0 0 2; 1 1 0 3; 3 0 10 1; 5 0 10 2; 4 1 10 3]);
withFacets = fcn_Timespace_makeFacetsFromVerts(triangle);
allSurfels = fcn_Timespace_makeSurfelsFromFacets(withFacets);
assert(isequal(fcn_Timespace_makeSurfelsFromFacets(withFacets, -1), ...
    fcn_Timespace_makeSurfelsFromFacets(withFacets, FigNum=-1), allSurfels));
assert(isequal(zeros(0,9), fcn_Timespace_makeSurfelsFromFacets(struct('flats',{},'sides',{}))));

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: Wrong inputs are errors, each with its own ID\n',figNum);
triangle = struct('vertices',[0 0 0 1; 2 0 0 2; 1 1 0 3; 3 0 10 1; 5 0 10 2; 4 1 10 3]);
withFacets = fcn_Timespace_makeFacetsFromVerts(triangle);
badCases = {
    {[1 2 3]},                       'Timespace:makeSurfelsFromFacets:badPolytopes';
    {triangle},                        'Timespace:makeSurfelsFromFacets:badPolytopes'; % no faces yet
    {withFacets, 3, 'FigNum', 3},    'Timespace:makeSurfelsFromFacets:badOption'};
for ith_case = 1:size(badCases,1)
    errorID = 'no error';
    try
        fcn_Timespace_makeSurfelsFromFacets(badCases{ith_case,1}{:});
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
withFacets = fcn_Timespace_makeFacetsFromVerts(struct('vertices',[0 0 0 1; 2 0 0 2; 1 1 0 3; 3 0 10 1; 5 0 10 2; 4 1 10 3]));
allSurfels = fcn_Timespace_makeSurfelsFromFacets(withFacets, FigNum=-1);
assert(isequal(size(allSurfels),[8 9]));

% Make sure plot did NOT open up
assert(isempty(findall(groot,'Type','figure')));

%% Compare speeds of normal mode, checks off by environment variable, and fast mode
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);

triangle = struct('vertices',[0 0 0 1; 2 0 0 2; 1 1 0 3; 3 0 10 1; 5 0 10 2; 4 1 10 3]);
withFacets = fcn_Timespace_makeFacetsFromVerts(triangle);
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
    allSurfels = fcn_Timespace_makeSurfelsFromFacets(withFacets, FigNum=[]);
end
slow_method = toc;

% Fast mode, FigNum=-1
waitbar(1/3, progressBar, 'Timing fast mode...');
tic;
for ith_test = 1:Niterations
    allSurfels = fcn_Timespace_makeSurfelsFromFacets(withFacets, FigNum=-1);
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
        allSurfels = fcn_Timespace_makeSurfelsFromFacets(withFacets, FigNum=[]);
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

%% BUG case B009: a wall with two corners
figNum = 90009;
fprintf(1,'Figure %.0f: BUG case B009: a wall with two corners\n',figNum);

% BoundedAStar's README3D.md shows a wall of two corners, but this function
% stopped with an error for one, because its flats are lines, not areas. It
% has two sides (there and back), so four triangles
wall = struct('vertices',[0 0 0 1; 0 1 0 2; 2 0 5 1; 2 1 5 2]);
allSurfels = fcn_Timespace_makeSurfelsFromFacets(fcn_Timespace_makeFacetsFromVerts(wall));
assert(isequal(size(allSurfels),[4 9]));
assert(isequal(allSurfels(1,:),[0 0 0 0 1 0 2 1 5]));

%% Fail conditions
if 1==0

    %% Fails because the obstacle has no faces yet
    fcn_Timespace_makeSurfelsFromFacets(struct('vertices',[0 0 0 1; 1 0 0 2; 0 1 0 3]));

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

