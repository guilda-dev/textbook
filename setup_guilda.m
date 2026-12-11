function s_root = setup_guilda()
% Find GUILDA and put it on the MATLAB path.
%
% >> setup_guilda              % GUILDA_ROOT, else the submodule guilda/
% >> s_root = setup_guilda();  % the GUILDA folder that was used
%
% GUILDA is looked for in this order:
%   1. the environment variable GUILDA_ROOT (a GUILDA checkout of your own),
%   2. the submodule guilda/ next to this file, when it is checked out.
% When neither is found, setup_guilda stops with an error that tells how to
% get one:
%   git submodule update --init --depth 1 guilda
% or, in MATLAB before calling setup_guilda:
%   setenv("GUILDA_ROOT", "/path/to/guilda")
% A GUILDA from another folder that is already on the path is removed from
% the path first (GUILDA.rmpath and its root folder), so the classes of only
% one GUILDA are found.
% The functions of GUILDA that this MATLAB session already ran (from the other
% folder and from the chosen one) are cleared, so their caches (persistent
% variables such as the settings of GUILDA.config) are built again from the
% chosen GUILDA; the workspace is not touched.
% Then the GUILDA root and its folders are added (GUILDA.addpath, without its
% log), as GUILDA does at startup, and one line tells which GUILDA is used.
% The folder figures_textbook next to this file is added too, so the live
% scripts there find network_example3bus and linear_model_example3bus from
% any current folder.
% Start GUILDA as usual afterwards (>> GUILDA) when its other startup
% operations are needed.
    arguments (Output)
        s_root (1,1) string  % Root folder of the GUILDA that was used.
    end
    s_here = string(fileparts(mfilename("fullpath")));
    s_env  = string(getenv("GUILDA_ROOT"));

    if strlength(s_env) > 0
        s_root   = s_env;
        s_source = "GUILDA_ROOT";
        if ~isfile(fullfile(s_root, "@GUILDA", "GUILDA.m"))
            error("setup_guilda:InvalidRoot", ...
                "GUILDA_ROOT is '%s', but @GUILDA/GUILDA.m is not found there.\n" + ...
                "Set GUILDA_ROOT to the root folder of a GUILDA checkout, or unset it to use the submodule guilda/.", s_root);
        end
    elseif isfile(fullfile(s_here, "guilda", "@GUILDA", "GUILDA.m"))
        s_root   = fullfile(s_here, "guilda");
        s_source = "submodule guilda/";
    else
        error("setup_guilda:NotFound", ...
            "GUILDA is not found: GUILDA_ROOT is not set and the submodule guilda/ is not checked out.\n" + ...
            "Either check out the submodule in a terminal at '%s':\n" + ...
            "  git submodule update --init --depth 1 guilda\n" + ...
            "or point GUILDA_ROOT to a GUILDA checkout of your own, in MATLAB before calling setup_guilda:\n" + ...
            "  setenv(""GUILDA_ROOT"", ""/path/to/guilda"")", s_here);
    end
    s_root = string(char(java.io.File(char(s_root)).getCanonicalPath()));

    % Another GUILDA on the path would shadow the classes of this one.
    s_found = string(which("GUILDA"));
    if strlength(s_found) > 0 && ~startsWith(s_found, fullfile(s_root, "@GUILDA") + filesep)
        s_other = string(GUILDA.pwd());
        try
            evalc("GUILDA.rmpath();");   % keeps the root folder on the path
        catch
            % GUILDA.rmpath of the other GUILDA may fail; its root is removed below
        end
        rmpath(s_other);
    end
    addpath(s_root);

    % Persistent caches of a GUILDA used earlier in this session would be stale:
    % MATLAB reloads a function only when its file changes, so after guilda/ is
    % checked out at another commit in place, an unchanged file such as
    % @GUILDA/config.m keeps the settings read from the earlier commit (a new
    % setting such as Startup.ModelFolder is then missing). Clearing a loaded
    % file by its full path drops it with its persistent variables; the paths
    % are matched as MATLAB loaded them (the roots that which returns).
    sv_prefix = string(fileparts(fileparts(which("GUILDA")))) + filesep;
    if strlength(s_found) > 0
        sv_prefix(end+1) = string(fileparts(fileparts(s_found))) + filesep;
    end
    sv_loaded = string(inmem("-completenames"));
    sv_loaded = sv_loaded(startsWith(sv_loaded, sv_prefix));
    if ~isempty(sv_loaded)
        clear(sv_loaded{:});
    end

    s_log = string(evalc("GUILDA.addpath();"));
    sv_failed = splitlines(s_log);
    sv_failed = sv_failed(contains(sv_failed, "failed", "IgnoreCase", true));
    if ~isempty(sv_failed)
        fprintf("%s\n", sv_failed);
    end

    addpath(fullfile(s_here, "figures_textbook"));

    fprintf("GUILDA: %s (%s)\n", s_root, s_source);
end
