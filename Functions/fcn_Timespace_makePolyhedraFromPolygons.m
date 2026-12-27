function timeSpacePolytopes = fcn_Timespace_makePolyhedraFromPolygons(polytopes, maxTranslationDistance, finalTime, figNum, options)
% fcn_Timespace_makePolyhedraFromPolygons
% Gives each flat obstacle (polytope) of a map a random, limited, constant
% velocity. A flat obstacle that moves is a solid shape in timespace, the
% space of x, y and time: this function returns the corners of that shape
% at time 0 and at the final time.
%
% FORMAT:
%
%       timeSpacePolytopes = fcn_Timespace_makePolyhedraFromPolygons( ...
%           polytopes, maxTranslationDistance, finalTime, (FigNum=figNum))
%
%      FigNum can also be given by position, as the last input, as calls
%      written for BoundedAStar do.
%
% INPUTS:
%
%      polytopes: the obstacles, a structure array with the fields xv and yv,
%      the x and y of each obstacle's corners, in order around it. The
%      MapGen library makes such maps.
%
%      maxTranslationDistance: the farthest any obstacle may move from time
%      0 to the final time. If it is at most half the smallest gap between
%      obstacles, no two of them can collide. The direction and the distance
%      are random: call rng first to get the same ones again.
%
%      finalTime: the time at which the motion ends (it starts at time 0)
%
%     (OPTIONAL INPUTS)
%
%      FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
%      Any units may be used, as long as all inputs agree.
%
% OUTPUTS:
%
%      timeSpacePolytopes: a structure array, one per obstacle, with the
%      field vertices: one row per corner per time, with the columns x, y,
%      time and corner number. The corner number says which corner at one
%      time is which corner at the next.
%
% DEPENDENCIES:
%
%      (none outside base MATLAB)
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_Timespace_makePolyhedraFromPolygons for a full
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
% - copied to new function from fcn_make_timespace_polyhedra_from_polygons
%   % to follow library convention
%
% 2025_08_15 by K. Hayes
% - updated fcn header and formatting
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In BoundedAStar: reads its own repo's debug flags; the plot formatting
%   % is given its axes
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from BoundedAStar, where it was
%   % fcn_BoundedAStar_makeTimespacePolyhedrafromPolygons
% - Function template v1.2: input checks with their own error IDs; FigNum by
%   % position or by name. The outlines are drawn with MATLAB's own plot, so
%   % MapGen is not needed
% - Fixed B005: no obstacle moves farther than maxTranslationDistance. Before,
%   % it could be 1.41 times as far
% - A map with no obstacles gives an empty result, not an error

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


% Declare the inputs. No checks here: they are in the gated section below.
arguments
    polytopes
    maxTranslationDistance
    finalTime
    figNum = []         % FigNum given by position
    options.FigNum = [] % Figure to plot into; [] for no plot, -1 for fast mode
end
if isempty(options.FigNum)
    options.FigNum = figNum;
elseif ~isempty(figNum)
    error('Timespace:makePolyhedraFromPolygons:badOption', 'Give the figure number once: by position or as FigNum, not both.');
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
        if ~isstruct(polytopes) || ~all(isfield(polytopes,{'xv','yv'}))
            error('Timespace:makePolyhedraFromPolygons:badPolytopes', ...
                'polytopes must be a structure array with the fields xv and yv.');
        end
        if ~isnumeric(maxTranslationDistance) || ~isscalar(maxTranslationDistance) || ~isfinite(maxTranslationDistance) || maxTranslationDistance<0
            error('Timespace:makePolyhedraFromPolygons:badDistance', 'maxTranslationDistance must be one number, 0 or more.');
        end
        if ~isnumeric(finalTime) || ~isscalar(finalTime) || ~isfinite(finalTime) || finalTime<=0
            error('Timespace:makePolyhedraFromPolygons:badTime', 'finalTime must be one number above 0.');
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

timeSpacePolytopes = struct('vertices',{}); % so that a map with no obstacles gives an empty result

for ith_polytope = 1:length(polytopes)
    % How far this obstacle moves in x and in y. rand is between 0 and 1, so
    % 2*(rand-0.5) is between -1 and 1: a random size and direction
    translationXY = 2*[(rand-0.5)*maxTranslationDistance (rand-0.5)*maxTranslationDistance];

    % x and y are each within the limit, but together they can be up to 1.41
    % times it: shorten such a motion to the limit, in the same direction
    distance = norm(translationXY);
    if distance>maxTranslationDistance
        translationXY = translationXY*maxTranslationDistance/distance;
    end

    % The corners at time 0, then the same corners, moved, at the final time
    cornersX = polytopes(ith_polytope).xv(:);
    cornersY = polytopes(ith_polytope).yv(:);
    numCorners = length(cornersX);
    cornerNumbers = (1:numCorners)';
    timeSpacePolytopes(ith_polytope).vertices = [ ...
        cornersX                  cornersY                  zeros(numCorners,1)          cornerNumbers;
        cornersX+translationXY(1) cornersY+translationXY(2) finalTime*ones(numCorners,1) cornerNumbers];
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

    for ith_polytope = 1:length(timeSpacePolytopes)
        % The outline at time 0
        cornersX = polytopes(ith_polytope).xv(:);
        cornersY = polytopes(ith_polytope).yv(:);
        plot3(axesHandle, cornersX([1:end 1]), cornersY([1:end 1]), zeros(length(cornersX)+1,1), 'b-', 'LineWidth', 2);

        % The corners at time 0 and at the final time
        vertices = timeSpacePolytopes(ith_polytope).vertices;
        plot3(axesHandle, vertices(:,1), vertices(:,2), vertices(:,3), 'k.', 'MarkerSize', 20);
    end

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
