function [denseVertices, timeSpacePolytopes] = fcn_Timespace_interpolatePolytopesInTime(timeSpacePolytopes, dt, figNum, options)
% fcn_Timespace_interpolatePolytopesInTime
% Adds corners to solid shapes in timespace (x, y and time), at times
% between those they already have, so that a planner has more points to
% route through.
%
% FORMAT:
%
%       [denseVertices, timeSpacePolytopes] = ...
%           fcn_Timespace_interpolatePolytopesInTime( ...
%           timeSpacePolytopes, dt, (FigNum=figNum))
%
%      FigNum can also be given by position, as the last input, as calls
%      written for BoundedAStar do.
%
% INPUTS:
%
%      timeSpacePolytopes: the solid shapes, a structure array with the
%      field vertices: one row per corner per time, with the columns x, y,
%      time and corner number. The corner number says which corner at one
%      time is which corner at the next.
%
%      dt: the time step. From each time a shape already has, corners are
%      added every dt, up to its next time.
%
%     (OPTIONAL INPUTS)
%
%      FigNum: a figure number to plot results; the shapes then need the
%      fields flats and sides too (fcn_Timespace_makeFacetsFromVerts). If
%      set to -1, skips any input checking or debugging, no figures will be
%      generated, and sets up code to maximize speed.
%
% OUTPUTS:
%
%      denseVertices: all corners of all shapes, old and added, with the
%      columns x, y, time and corner number
%
%      timeSpacePolytopes: the input, with the field dense_vertices: the
%      corners of each shape, old and added
%
% DEPENDENCIES:
%
%      fcn_Timespace_makeSurfelsFromFacets (for the plot only)
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_Timespace_interpolatePolytopesInTime for a full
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
% - copied to new function from fcn_interpolate_polytopes_in_time to
%   % follow library convention
%
% 2025_08_13 by K. Hayes
% - updated fcn header and formatting
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In BoundedAStar: reads its own repo's debug flags; the plot formatting
%   % is given its axes
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from BoundedAStar, where it was
%   % fcn_BoundedAStar_interpolatePolytopesInTime
% - Function template v1.2: input checks with their own error IDs; FigNum by
%   % position or by name

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


% Declare the inputs. No checks here: they are in the gated section below.
arguments
    timeSpacePolytopes
    dt
    figNum = []         % FigNum given by position
    options.FigNum = [] % Figure to plot into; [] for no plot, -1 for fast mode
end
if isempty(options.FigNum)
    options.FigNum = figNum;
elseif ~isempty(figNum)
    error('Timespace:interpolatePolytopesInTime:badOption', 'Give the figure number once: by position or as FigNum, not both.');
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
        if ~isstruct(timeSpacePolytopes) || ~isfield(timeSpacePolytopes,'vertices')
            error('Timespace:interpolatePolytopesInTime:badPolytopes', ...
                'timeSpacePolytopes must be a structure array with the field vertices.');
        end
        for ith_polytope = 1:length(timeSpacePolytopes)
            vertices = timeSpacePolytopes(ith_polytope).vertices;
            if ~isnumeric(vertices) || size(vertices,2)~=4 || length(unique(vertices(:,3)))<2
                error('Timespace:interpolatePolytopesInTime:badPolytopes', ...
                    'Obstacle %.0f: vertices must have 4 columns (x, y, time and corner number) and at least two times.', ith_polytope);
            end
        end
        if ~isnumeric(dt) || ~isscalar(dt) || ~isfinite(dt) || dt<=0
            error('Timespace:interpolatePolytopesInTime:badTimeStep', 'dt must be one number above 0.');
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

denseByPolytope = cell(length(timeSpacePolytopes),1);
for ith_polytope = 1:length(timeSpacePolytopes)
    vertices = timeSpacePolytopes(ith_polytope).vertices;

    % Every dt from each time to the next
    uniqueTimes = unique(vertices(:,3));
    denseTimes = [];
    for ith_time = 2:length(uniqueTimes)
        denseTimes = [denseTimes; (uniqueTimes(ith_time-1):dt:uniqueTimes(ith_time))']; %#ok<AGROW>
    end
    denseTimes = unique(denseTimes);

    % Where each corner is at those times, on a straight line between the
    % times it already has
    addedVertices = cell(0,1);
    cornerNumbers = unique(vertices(:,4))';
    for thisNumber = cornerNumbers
        thisCorner = vertices(vertices(:,4)==thisNumber,:);
        addedVertices{end+1,1} = [interp1(thisCorner(:,3),thisCorner(:,1:2),denseTimes) ...
            denseTimes thisNumber*ones(length(denseTimes),1)]; %#ok<AGROW>
    end
    denseByPolytope{ith_polytope} = unique([vertices; vertcat(addedVertices{:})],'rows');
    timeSpacePolytopes(ith_polytope).dense_vertices = denseByPolytope{ith_polytope};
end
denseVertices = vertcat(zeros(0,4), denseByPolytope{:});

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

    % The shapes, then the old corners (red) and the added ones (green)
    fcn_Timespace_makeSurfelsFromFacets(timeSpacePolytopes, FigNum=figNum);
    axesHandle = gca(figure(figNum));
    oldVertices = vertcat(timeSpacePolytopes.vertices);
    plot3(axesHandle, oldVertices(:,1), oldVertices(:,2), oldVertices(:,3), '.', ...
        'MarkerSize',20, 'Color','red', 'DisplayName','Corners given');
    plot3(axesHandle, denseVertices(:,1), denseVertices(:,2), denseVertices(:,3), '.', ...
        'MarkerSize',10, 'Color',[0 0.6 0], 'DisplayName','Corners given and added');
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
