function routeDense = fcn_Timespace_interpolateRouteSpatially(route, spacing, figNum, options)
% fcn_Timespace_interpolateRouteSpatially
% Adds points to a flat route (x and y), evenly along each of its straight
% pieces. Use it to plan again from points along a first route (called
% threadpulling).
%
% FORMAT:
%
%       routeDense = fcn_Timespace_interpolateRouteSpatially( ...
%           route, spacing, (FigNum=figNum))
%
%      FigNum can also be given by position, as the last input, as calls
%      written for BoundedAStar do.
%
% INPUTS:
%
%      route: the points of the route, in order, one per row, with the
%      columns x and y. More columns, such as a point number, are allowed
%      and not used.
%
%      spacing: the desired distance between neighboring points
%
%     (OPTIONAL INPUTS)
%
%      FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%      routeDense: the points of the route, old and added, in order, with
%      the columns x and y
%
% DEPENDENCIES:
%
%      (none outside base MATLAB)
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_Timespace_interpolateRouteSpatially for a full
%       test suite.
%
% This function was written in January 2024 by Steve Harnett
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2024, January by Steve Harnett
% - first write of function
%
% 2025_07_17 by K. Hayes, kxh1031@psu.edu
% - copied to new function from fcn_interpolate_route_spatially to follow
%   % library convention
%
% 2025_08_11 by K. Hayes
% - updated function header and formatting
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In BoundedAStar: reads its own repo's debug flags
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from BoundedAStar, where it was
%   % fcn_BoundedAStar_interpolateRouteSpatially
% - Function template v1.2: input checks with their own error IDs, so
%   % DebugTools is not needed; FigNum by position or by name

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


% Declare the inputs. No checks here: they are in the gated section below.
arguments
    route
    spacing
    figNum = []         % FigNum given by position
    options.FigNum = [] % Figure to plot into; [] for no plot, -1 for fast mode
end
if isempty(options.FigNum)
    options.FigNum = figNum;
elseif ~isempty(figNum)
    error('Timespace:interpolateRouteSpatially:badOption', 'Give the figure number once: by position or as FigNum, not both.');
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
        if ~isnumeric(route) || ~ismatrix(route) || isempty(route) || size(route,2)<2 || any(~isfinite(route(:,1:2)),'all')
            error('Timespace:interpolateRouteSpatially:badRoute', ...
                'route must hold finite numbers, one point per row, with the columns x and y.');
        end
        if ~isnumeric(spacing) || ~isscalar(spacing) || ~isfinite(spacing) || spacing<=0
            error('Timespace:interpolateRouteSpatially:badSpacing', 'spacing must be one number above 0.');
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

routeXY = route(:,1:2);
routePieces = cell(size(routeXY,1)-1,1);
for ith_piece = 1:size(routeXY,1)-1
    pieceStart = routeXY(ith_piece,:);
    pieceEnd   = routeXY(ith_piece+1,:);
    numPoints = norm(pieceEnd-pieceStart)/spacing;
    if pieceStart(1)~=pieceEnd(1)
        denseX = linspace(pieceStart(1),pieceEnd(1),numPoints)';
        denseY = interp1([pieceStart(1) pieceEnd(1)],[pieceStart(2) pieceEnd(2)],denseX);
    else
        denseY = linspace(pieceStart(2),pieceEnd(2),numPoints)';
        denseX = interp1([pieceStart(2) pieceEnd(2)],[pieceStart(1) pieceEnd(1)],denseY);
    end
    routePieces{ith_piece} = [denseX denseY];
end
routeDense = unique(vertcat(routePieces{:}),'stable','rows');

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
    xlabel(axesHandle,'x');
    ylabel(axesHandle,'y');

    plot(axesHandle, routeXY(:,1), routeXY(:,2), 'k-o', 'LineWidth',3, 'MarkerSize',6, 'DisplayName','Points given');
    plot(axesHandle, routeDense(:,1), routeDense(:,2), 'm--.', 'LineWidth',1, 'MarkerSize',12, 'DisplayName','Points given and added');
    plot(axesHandle, routeXY(1,1), routeXY(1,2), 'x', 'Color',[0 0.6 0], 'MarkerSize',12, 'LineWidth',2, 'DisplayName','Start');
    plot(axesHandle, routeXY(end,1), routeXY(end,2), 'rx', 'MarkerSize',12, 'LineWidth',2, 'DisplayName','Finish');
    legend(axesHandle,'Location','best');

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
