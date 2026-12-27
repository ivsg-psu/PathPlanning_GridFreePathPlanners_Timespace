function routeDense = fcn_Timespace_interpolateRouteInTime(route, dt, figNum, options)
% fcn_Timespace_interpolateRouteInTime
% Adds points to a route in timespace (x, y and time), every dt in time.
% Use it before an animation, or to give a moving finish more points.
%
% FORMAT:
%
%       routeDense = fcn_Timespace_interpolateRouteInTime( ...
%           route, dt, (FigNum=figNum))
%
%      FigNum can also be given by position, as the last input, as calls
%      written for BoundedAStar do.
%
% INPUTS:
%
%      route: the points of the route, one per row, with the columns x, y
%      and time. More columns, such as a point number, are allowed and not
%      used.
%
%      dt: the time step. From each point of the route, points are added
%      every dt, up to the next point.
%
%     (OPTIONAL INPUTS)
%
%      FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%      routeDense: the points of the route, old and added, in order of time,
%      with the columns x, y and time
%
% DEPENDENCIES:
%
%      (none outside base MATLAB)
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_Timespace_interpolateRouteInTime for a full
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
% - copied to new function from fcn_interpolate_route_in_time to follow
%   % library convention
%
% 2025_08_13 by K. Hayes
% - updated fcn header and formatting
% - moved plotting into fcn
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In BoundedAStar: reads its own repo's debug flags; the plot formatting
%   % is given its axes
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from BoundedAStar, where it was
%   % fcn_BoundedAStar_interpolateRouteInTime
% - Function template v1.2: input checks with their own error IDs; FigNum by
%   % position or by name
% - Fixed B001: the route keeps its last point when dt does not divide the
%   % last stretch, and a route of one point is returned as it is
% - Fixed B002: a route in two places at one time is an error. Before, the
%   % whole route was put at its first point

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


% Declare the inputs. No checks here: they are in the gated section below.
arguments
    route
    dt
    figNum = []         % FigNum given by position
    options.FigNum = [] % Figure to plot into; [] for no plot, -1 for fast mode
end
if isempty(options.FigNum)
    options.FigNum = figNum;
elseif ~isempty(figNum)
    error('Timespace:interpolateRouteInTime:badOption', 'Give the figure number once: by position or as FigNum, not both.');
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
        if ~isnumeric(route) || ~ismatrix(route) || isempty(route) || size(route,2)<3 || any(~isfinite(route(:,1:3)),'all')
            error('Timespace:interpolateRouteInTime:badRoute', ...
                'route must hold finite numbers, one point per row, with the columns x, y and time.');
        end
        differentPoints = unique(route(:,1:3),'rows');
        if length(unique(differentPoints(:,3)))<size(differentPoints,1)
            error('Timespace:interpolateRouteInTime:twoPlacesAtOneTime', 'The route is in two places at one time.');
        end
        if ~isnumeric(dt) || ~isscalar(dt) || ~isfinite(dt) || dt<=0
            error('Timespace:interpolateRouteInTime:badTimeStep', 'dt must be one number above 0.');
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

% The points in order of time, each once
routeXYT = sortrows(unique(route(:,1:3),'rows'),3);

% Every dt from each point's time to the next, and the times of the points
% themselves: dt may not divide the last stretch
uniqueTimes = unique(routeXYT(:,3));
denseTimes = uniqueTimes;
for ith_time = 2:length(uniqueTimes)
    denseTimes = [denseTimes; (uniqueTimes(ith_time-1):dt:uniqueTimes(ith_time))']; %#ok<AGROW>
end
denseTimes = unique(denseTimes);

% Where the route is at those times, on a straight line between its points
if size(routeXYT,1)==1
    routeDense = routeXYT; % one point: there is nothing to add
else
    routeDense = [interp1(routeXYT(:,3),routeXYT(:,1:2),denseTimes) denseTimes];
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

    % Add to what the figure already shows. Every plotting call is given its
    % axes, so nothing can land in another figure
    figHandle = figure(figNum);
    axesHandle = gca(figHandle);
    hold(axesHandle,'on');
    box(axesHandle,'on');
    view(axesHandle,[36 30]);
    xlabel(axesHandle,'x');
    ylabel(axesHandle,'y');
    zlabel(axesHandle,'t');

    plot3(axesHandle, route(:,1), route(:,2), route(:,3), 'rx', 'MarkerSize',10, 'DisplayName','Points given');
    plot3(axesHandle, routeDense(:,1), routeDense(:,2), routeDense(:,3), '.', ...
        'MarkerSize',10, 'Color',[0 0.6 0], 'DisplayName','Points given and added');
    legend(axesHandle);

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

% (none)
