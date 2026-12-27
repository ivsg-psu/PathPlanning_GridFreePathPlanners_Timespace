function allSurfels = fcn_Timespace_makeSurfelsFromFacets(timeSpacePolytopes, figNum, options)
% fcn_Timespace_makeSurfelsFromFacets
% Cuts the facets (faces) of solid shapes in timespace (x, y and time) into
% triangles, called surfels (surface elements). A planner needs triangles to
% check whether a straight piece of a route goes through an obstacle.
%
% FORMAT:
%
%       allSurfels = fcn_Timespace_makeSurfelsFromFacets( ...
%           timeSpacePolytopes, (FigNum=figNum))
%
%      FigNum can also be given by position, as the last input, as calls
%      written for BoundedAStar do.
%
% INPUTS:
%
%      timeSpacePolytopes: the solid shapes, a structure array with the
%      fields flats and sides, as fcn_Timespace_makeFacetsFromVerts returns
%      it: each row is a facet, and every 4 columns are one corner of it (x,
%      y, time and corner number)
%
%     (OPTIONAL INPUTS)
%
%      FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%      allSurfels: the triangles of all shapes, an N x 9 matrix, one triangle
%      per row: x1 y1 t1 x2 y2 t2 x3 y3 t3. For each shape, first those of
%      the flats, then two for each side.
%
% DEPENDENCIES:
%
%      (none outside base MATLAB)
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_Timespace_makeSurfelsFromFacets for a full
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
% - copied to new function from fcn_make_triangular_surfels_from_facets to
%   % follow library convention
%
% 2025_08_15 by K. Hayes
% - updated fcn header and formatting
% - moved plotting into fcn debug section
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In BoundedAStar: reads its own repo's debug flags; the plot formatting
%   % is given its axes
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from BoundedAStar, where it was
%   % fcn_BoundedAStar_makeTriangularSurfelsFromFacets
% - Function template v1.2: input checks with their own error IDs; FigNum by
%   % position or by name. The plot draws all triangles in one patch, and no
%   % longer uses random colors, which changed the random numbers a caller
%   % got afterward
% - Fixed B009: a wall of two corners is allowed. It has no flats to cut up,
%   % only sides

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


% Declare the inputs. No checks here: they are in the gated section below.
arguments
    timeSpacePolytopes
    figNum = []         % FigNum given by position
    options.FigNum = [] % Figure to plot into; [] for no plot, -1 for fast mode
end
if isempty(options.FigNum)
    options.FigNum = figNum;
elseif ~isempty(figNum)
    error('Timespace:makeSurfelsFromFacets:badOption', 'Give the figure number once: by position or as FigNum, not both.');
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
        if ~isstruct(timeSpacePolytopes) || ~all(isfield(timeSpacePolytopes,{'flats','sides'}))
            error('Timespace:makeSurfelsFromFacets:badPolytopes', ...
                'timeSpacePolytopes must be a structure array with the fields flats and sides (from fcn_Timespace_makeFacetsFromVerts).');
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

surfelsByPolytope = cell(length(timeSpacePolytopes),1);
for ith_polytope = 1:length(timeSpacePolytopes)
    flats = timeSpacePolytopes(ith_polytope).flats;
    sides = timeSpacePolytopes(ith_polytope).sides;

    % The flats: the obstacle's outline at each time, cut into triangles by
    % MATLAB's triangulation
    surfelsOfFlats = cell(size(flats,1),1);
    for ith_flat = 1:size(flats,1)
        corners = reshape(flats(ith_flat,:),4,[])'; % one corner per row: x y t number
        if size(corners,1)<3 || polyarea(corners(:,1),corners(:,2))==0
            surfelsOfFlats{ith_flat} = zeros(0,9); % a wall with no thickness has no area to cut up
            continue;
        end
        flatTriangulation = triangulation(polyshape(corners(:,1),corners(:,2)));
        points = flatTriangulation.Points;
        triangles = flatTriangulation.ConnectivityList; % each row: the point numbers of one triangle
        times = corners(1,3)*ones(size(triangles,1),1); % a flat is at one time
        surfelsOfFlats{ith_flat} = [points(triangles(:,1),:) times points(triangles(:,2),:) times points(triangles(:,3),:) times];
    end

    % The sides: each has four corners, so it is cut along a diagonal into
    % corners 1 2 3 and corners 1 3 4
    surfelsOfSides = nan(2*size(sides,1),9);
    surfelsOfSides(1:2:end,:) = sides(:,[1:3 5:7 9:11]);
    surfelsOfSides(2:2:end,:) = sides(:,[1:3 9:11 13:15]);

    surfelsByPolytope{ith_polytope} = [vertcat(surfelsOfFlats{:}); surfelsOfSides];
end
allSurfels = vertcat(zeros(0,9), surfelsByPolytope{:});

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

    % One patch with every triangle. Its colors go through MATLAB's usual list
    numSurfels = size(allSurfels,1);
    patch(axesHandle, 'Vertices',reshape(allSurfels',3,[])', 'Faces',reshape(1:3*numSurfels,3,[])', ...
        'FaceVertexCData',lines(numSurfels), 'FaceColor','flat', 'FaceAlpha',0.3, 'HandleVisibility','off');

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
