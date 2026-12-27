function fileName = fcn_Timespace_animatePathPlan(start, finish, timeSpacePolytopes, routeDense, dt, xLimits, yLimits, figNum, options)
% fcn_Timespace_animatePathPlan
% Saves an animated GIF of a route through moving obstacles: one flat (x and
% y) picture for each point of the route, with the vehicle, the route so
% far, and the obstacles where they are at that time.
%
% FORMAT:
%
%       fileName = fcn_Timespace_animatePathPlan(start, finish, ...
%           timeSpacePolytopes, routeDense, dt, xLimits, yLimits, ...
%           (FileName=fileName), (Overwrite=overwrite), (FigNum=figNum))
%
%      FigNum can also be given by position, as the last input, as calls
%      written for BoundedAStar do.
%
% INPUTS:
%
%      start: the start point: x, y and time
%
%      finish: the finish, one row per time if it moves: x, y and time
%
%      timeSpacePolytopes: the obstacles, a structure array with the field
%      vertices: one row per corner per time, with the columns x, y, time
%      and corner number. Between its times, an obstacle moves in a straight
%      line; before its first time and after its last it is not drawn. If
%      there is no field vertices, the field dense_vertices is used
%      (fcn_Timespace_interpolatePolytopesInTime).
%
%      routeDense: the points of the route, in order of time, one per row,
%      with the columns x, y and time (fcn_Timespace_interpolateRouteInTime)
%
%      dt: the time from one picture to the next. The GIF shows each picture
%      for dt/10 seconds.
%
%      xLimits, yLimits: the limits of the plot, each a lower and an upper
%      number
%
%     (OPTIONAL INPUTS)
%
%      FileName: the GIF file to write. Default is timespace_animation.gif
%      in MATLAB's current folder.
%
%      Overwrite: true to replace that file if it is already there. Default
%      is false: the function then stops with an error.
%
%      FigNum: a figure number to draw the pictures in; it stays open with
%      the last one. By default they are drawn in a hidden figure. If set to
%      -1, the same, and input checking and debugging are skipped.
%
% OUTPUTS:
%
%      fileName: the name of the GIF file
%
% DEPENDENCIES:
%
%      (none outside base MATLAB)
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_Timespace_animatePathPlan for a full
%       test suite.
%
% This function was written in summer 2023 by Steve Harnett
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2023, summer by Steve Harnett
% - first write of function
%
% 2025_07_17 by K. Hayes, kxh1031@psu.edu
% - copied to new function from fcn_animate_timespace_path_plan to follow
%   % library conventions
%
% 2025_08_25 by K. Hayes
% - updated fcn header and formatting
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In BoundedAStar: reads its own repo's debug flags; the frames are drawn
%   % in a figure and axes named by their handles
%
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In BoundedAStar: asks before replacing a GIF only if it is in the
%   % current folder
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from BoundedAStar, where it was
%   % fcn_BoundedAStar_animateTimespacePathPlan
% - Function template v1.2: input checks with their own error IDs; FigNum by
%   % position or by name
% - Writes the GIF with MATLAB's own getframe and imwrite, so the outside
%   % function gif is not needed. An existing file is replaced only with
%   % Overwrite=true, where gif opened a question window
% - Fixed B007: it closed every open figure
% - Fixed B008: it stopped with an error at a route time that was not also
%   % a time of the obstacles

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


% Declare the inputs. No checks here: they are in the gated section below.
arguments
    start
    finish
    timeSpacePolytopes
    routeDense
    dt
    xLimits
    yLimits
    figNum = []               % FigNum given by position
    options.FileName = ''     % '' for timespace_animation.gif in the current folder
    options.Overwrite = false % true to replace a file that is already there
    options.FigNum = []       % Figure to draw in; [] for a hidden one, -1 for fast mode
end
if isempty(options.FigNum)
    options.FigNum = figNum;
elseif ~isempty(figNum)
    error('Timespace:animatePathPlan:badOption', 'Give the figure number once: by position or as FigNum, not both.');
end

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the FigNum option is given
% a value of -1, which is not a valid figure number.
flag_max_speed = 0; % The default. This runs code with all error checking
if isequal(options.FigNum,-1)
    flag_do_debug = 0; % Flag to plot the results for debugging
    flag_check_inputs = 0; % Flag to perform input checking
    flag_max_speed = 1;
else
    % Check to see if we are externally setting debug mode to be "on"
    flag_do_debug = 0; % Flag to plot the results for debugging
    flag_check_inputs = 1; % Flag to perform input checking
    MATLABFLAG_TIMESPACE_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_TIMESPACE_FLAG_CHECK_INPUTS");
    MATLABFLAG_TIMESPACE_FLAG_DO_DEBUG = getenv("MATLABFLAG_TIMESPACE_FLAG_DO_DEBUG");
    if ~isempty(MATLABFLAG_TIMESPACE_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_TIMESPACE_FLAG_DO_DEBUG)
        flag_do_debug = str2double(MATLABFLAG_TIMESPACE_FLAG_DO_DEBUG);
        flag_check_inputs  = str2double(MATLABFLAG_TIMESPACE_FLAG_CHECK_INPUTS);
    end
end

% flag_do_debug = 1;

if flag_do_debug % If debugging is on, print on entry/exit to the function
    st = dbstack; %#ok<*UNRCH>
    fprintf(1,'STARTING function: %s, in file: %s\n',st(1).name,st(1).file);
    debug_figNum = 999978; %#ok<NASGU>
else
    debug_figNum = []; %#ok<NASGU>
end

%% check input arguments?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____                   _
%  |_   _|                 | |
%    | |  _ __  _ __  _   _| |_ ___
%    | | | '_ \| '_ \| | | | __/ __|
%   _| |_| | | | |_) | |_| | |_\__ \
%  |_____|_| |_| .__/ \__,_|\__|___/
%              | |
%              |_|
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Inputs
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if 0==flag_max_speed
    if flag_check_inputs
        if ~isnumeric(start) || size(start,2)<3 || ~isnumeric(finish) || size(finish,2)<3
            error('Timespace:animatePathPlan:badPoint', 'start and finish must have the columns x, y and time.');
        end
        if ~isstruct(timeSpacePolytopes) || ~any(isfield(timeSpacePolytopes,{'vertices','dense_vertices'}))
            error('Timespace:animatePathPlan:badPolytopes', ...
                'timeSpacePolytopes must be a structure array with the field vertices or dense_vertices.');
        end
        if ~isnumeric(routeDense) || isempty(routeDense) || size(routeDense,2)<3
            error('Timespace:animatePathPlan:badRoute', 'routeDense must have the columns x, y and time, one point per row.');
        end
        if ~isnumeric(dt) || ~isscalar(dt) || ~isfinite(dt) || dt<=0
            error('Timespace:animatePathPlan:badTimeStep', 'dt must be one number above 0.');
        end
        if ~isnumeric(xLimits) || numel(xLimits)~=2 || xLimits(1)>=xLimits(2) || ~isnumeric(yLimits) || numel(yLimits)~=2 || yLimits(1)>=yLimits(2)
            error('Timespace:animatePathPlan:badLimits', 'xLimits and yLimits must each be a lower and an upper number.');
        end
    end
end

% Does user want to show the plots?
flag_do_plots = 0; % Default is to NOT show plots
if (0==flag_max_speed)
    temp = options.FigNum;
    if ~isempty(temp) % Did the user NOT give an empty figure number?
        figNum = temp;
        flag_do_plots = 1;
    end
end

% Which file to write? Never replace one unless asked to, even in fast mode
fileName = char(options.FileName);
if isempty(fileName)
    fileName = fullfile(pwd,'timespace_animation.gif');
end
if isfile(fileName) && ~options.Overwrite
    error('Timespace:animatePathPlan:fileExists', 'There is already a file %s. Use Overwrite=true to replace it, or another FileName.', fileName);
end

%% Main code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   __  __       _
%  |  \/  |     (_)
%  | \  / | __ _ _ _ __
%  | |\/| |/ _` | | '_ \
%  | |  | | (_| | | | | |
%  |_|  |_|\__,_|_|_| |_|
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% The pictures are drawn in the figure asked for, or in a hidden one of this
% function's own. No other figure is touched
if flag_do_plots
    figHandle = figure(figNum);
    clf(figHandle);
else
    figHandle = figure('Visible','off', 'Units','pixels', 'Position',[100 100 560 420]);
    closeHiddenFigure = onCleanup(@() close(figHandle)); % also after an error
end
set(figHandle,'Color','white');

if isfield(timeSpacePolytopes,'vertices')
    verticesField = 'vertices';
else
    verticesField = 'dense_vertices';
end

for ith_frame = 1:size(routeDense,1)
    thisTime = routeDense(ith_frame,3);

    clf(figHandle);
    axesHandle = axes('Parent',figHandle);
    hold(axesHandle,'on');
    box(axesHandle,'on');
    title(axesHandle,sprintf('Route through moving obstacles, t = %.2f', thisTime));
    xlabel(axesHandle,'x');
    ylabel(axesHandle,'y');
    xlim(axesHandle,xLimits);
    ylim(axesHandle,yLimits);

    % The obstacles at this time
    for ith_polytope = 1:length(timeSpacePolytopes)
        cornersXY = fcn_INTERNAL_findCornersAtTime(timeSpacePolytopes(ith_polytope).(verticesField), thisTime, dt);
        fill(axesHandle, cornersXY(:,1), cornersXY(:,2), 'b', 'FaceAlpha',0.2);
    end

    % The route so far, the vehicle, the start, and the finish: all its
    % places as a dashed line, and the one at this time
    plot(axesHandle, routeDense(1:ith_frame,1), routeDense(1:ith_frame,2), 'k-', 'LineWidth',2);
    plot(axesHandle, routeDense(ith_frame,1), routeDense(ith_frame,2), 'kx');
    plot(axesHandle, start(:,1), start(:,2), 'gx');
    plot(axesHandle, finish(:,1), finish(:,2), 'r--');
    finishNow = abs(finish(:,3)-thisTime) <= dt*1e-6; % the same time, up to rounding
    plot(axesHandle, finish(finishNow,1), finish(finishNow,2), 'rx');

    % Add the picture to the file
    frame = getframe(figHandle);
    [picture, colorMap] = rgb2ind(frame.cdata, 256, 'nodither');
    if ith_frame==1
        imwrite(picture, colorMap, fileName, 'gif', 'LoopCount',Inf, 'DelayTime',dt/10);
    else
        imwrite(picture, colorMap, fileName, 'gif', 'WriteMode','append', 'DelayTime',dt/10);
    end
end

%% Plot the results (for debugging)?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____       _
%  |  __ \     | |
%  | |  | | ___| |__  _   _  __ _
%  | |  | |/ _ \ '_ \| | | |/ _` |
%  | |__| |  __/ |_) | |_| | (_| |
%  |_____/ \___|_.__/ \__,_|\__, |
%                            __/ |
%                           |___/
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if flag_do_plots

    % (nothing to do: the last picture is still in the figure)

end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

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

%% fcn_INTERNAL_findCornersAtTime
function cornersXY = fcn_INTERNAL_findCornersAtTime(vertices, thisTime, dt)
% Where an obstacle's corners are at a time, in order of corner number, on a
% straight line between the times it has. No rows if it is not there then
cornersXY = zeros(0,2);
tolerance = dt*1e-6; % so that rounding does not hide it at its first and last time
if thisTime < min(vertices(:,3))-tolerance || thisTime > max(vertices(:,3))+tolerance
    return;
end
thisTime = min(max(thisTime,min(vertices(:,3))),max(vertices(:,3)));
for thisNumber = unique(vertices(:,4))'
    thisCorner = vertices(vertices(:,4)==thisNumber,:);
    if size(thisCorner,1)==1
        cornersXY(end+1,:) = thisCorner(1,1:2); %#ok<AGROW>
    else
        cornersXY(end+1,:) = interp1(thisCorner(:,3), thisCorner(:,1:2), thisTime); %#ok<AGROW>
    end
end
end % Ends fcn_INTERNAL_findCornersAtTime
