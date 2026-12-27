function timeSpacePolytopes = fcn_Timespace_makeFacetsFromVerts(timeSpacePolytopes, figNum, options)
% fcn_Timespace_makeFacetsFromVerts
% Joins the corners of each solid shape in timespace (x, y and time) into
% facets, the faces of the shape: "flats", the obstacle at each time, and
% "sides", each edge of the obstacle as it moves from one time to the next.
%
% FORMAT:
%
%       timeSpacePolytopes = fcn_Timespace_makeFacetsFromVerts( ...
%           timeSpacePolytopes, (FigNum=figNum))
%
%      FigNum can also be given by position, as the last input, as calls
%      written for BoundedAStar do.
%
% INPUTS:
%
%      timeSpacePolytopes: the solid shapes, a structure array with the
%      field vertices: one row per corner per time, with the columns x, y,
%      time and corner number. Corner numbers follow the outline of the
%      obstacle, and every corner is there once at every time.
%      fcn_Timespace_makePolyhedraFromPolygons makes such shapes.
%
%     (OPTIONAL INPUTS)
%
%      FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%      timeSpacePolytopes: the input, with two more fields. In both, each
%      row is a facet, and every 4 columns are one corner of it (x, y, time
%      and corner number):
%
%        flats: one row per time, with every corner of the obstacle. A
%        triangle at two times gives 2 rows of 3*4 = 12 columns.
%
%        sides: one row per edge of the obstacle and pair of neighboring
%        times, with 4 corners (16 columns): the edge at the earlier time,
%        then the edge at the later time, in order around the facet.
%
% DEPENDENCIES:
%
%      fcn_Timespace_makeSurfelsFromFacets (for the plot only)
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_Timespace_makeFacetsFromVerts for a full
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
% - copied to new function from fcn_make_facets_from_verts to follow
%   % library convention
%
% 2025_08_14 by K. Hayes
% - updated fcn header and formatting
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In BoundedAStar: reads its own repo's debug flags; the plot formatting
%   % is given its axes
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from BoundedAStar, where it was
%   % fcn_BoundedAStar_makeFacetsFromVerts
% - Function template v1.2: input checks with their own error IDs; FigNum by
%   % position or by name. The plot no longer uses random colors, which
%   % changed the random numbers a caller got afterward
% - Fixed B006: the flats follow the corner numbers, not the order of the rows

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
    error('Timespace:makeFacetsFromVerts:badOption', 'Give the figure number once: by position or as FigNum, not both.');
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
            error('Timespace:makeFacetsFromVerts:badPolytopes', ...
                'timeSpacePolytopes must be a structure array with the field vertices.');
        end
        for ith_polytope = 1:length(timeSpacePolytopes)
            vertices = timeSpacePolytopes(ith_polytope).vertices;
            if ~isnumeric(vertices) || size(vertices,2)~=4 || isempty(vertices) || any(~isfinite(vertices(:)))
                error('Timespace:makeFacetsFromVerts:badPolytopes', ...
                    'Obstacle %.0f: vertices must be finite numbers in 4 columns: x, y, time and corner number.', ith_polytope);
            end
            numExpected = length(unique(vertices(:,3)))*length(unique(vertices(:,4)));
            if size(vertices,1)~=numExpected || size(unique(vertices(:,3:4),'rows'),1)~=numExpected
                error('Timespace:makeFacetsFromVerts:missingCorner', ...
                    'Obstacle %.0f: every corner number must be there once at every time.', ith_polytope);
            end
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

for ith_polytope = 1:length(timeSpacePolytopes)
    vertices = timeSpacePolytopes(ith_polytope).vertices;
    uniqueTimes = unique(vertices(:,3));
    cornerNumbers = unique(vertices(:,4));
    numTimes = length(uniqueTimes);
    numCorners = length(cornerNumbers);

    flats = nan(numTimes, numCorners*4);       % one flat per time
    sides = nan(numCorners*(numTimes-1), 4*4); % one side per edge and pair of times
    ith_side = 0;

    for ith_time = 1:numTimes
        theseVertices = sortrows(vertices(vertices(:,3)==uniqueTimes(ith_time),:),4); % in order of corner number
        flats(ith_time,:) = reshape(theseVertices.',1,[]); % all corners on one row

        if ith_time>1
            for ith_corner = 1:numCorners
                % The edge from this corner to the next; the last corner's
                % edge goes back to the first
                nextCorner = mod(ith_corner,numCorners)+1;
                thisNumber = cornerNumbers(ith_corner);
                nextNumber = cornerNumbers(nextCorner);
                sideVertices = [ ...
                    previousVertices(previousVertices(:,4)==thisNumber,:);
                    previousVertices(previousVertices(:,4)==nextNumber,:);
                    theseVertices(theseVertices(:,4)==nextNumber,:);
                    theseVertices(theseVertices(:,4)==thisNumber,:)];
                ith_side = ith_side + 1;
                sides(ith_side,:) = reshape(sideVertices.',1,[]);
            end
        end
        previousVertices = theseVertices;
    end
    timeSpacePolytopes(ith_polytope).flats = flats;
    timeSpacePolytopes(ith_polytope).sides = sides;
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

    % The facets are drawn as the triangles they are cut into
    fcn_Timespace_makeSurfelsFromFacets(timeSpacePolytopes, FigNum=figNum);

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
