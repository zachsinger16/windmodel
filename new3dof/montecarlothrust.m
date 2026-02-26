% prepare original vectors (convert tables/timetables to arrays if needed)
orig_thrust = T_data;
orig_t = t_data;
if istable(orig_thrust) || istimetable(orig_thrust)
    orig_thrust = orig_thrust{:,1};
end
if istable(orig_t) || istimetable(orig_t)
    orig_t = orig_t{:,1};
end
orig_thrust = orig_thrust(:);
orig_t = orig_t(:);

nTrials = 1000;
nPoints = numel(orig_thrust);
if nPoints ~= 27
    error('Expected 27 points in input vectors.');
end

% Preallocate arrays: dimensions (nPoints x nTrials)
thrust_trials = zeros(nPoints, nTrials);
t_trials = zeros(nPoints, nTrials);

% Random variations: thrust up to +/-15%, time up to +/-13%
% Use uniform distribution in [-1,1] scaled accordingly
rng('shuffle'); % optional: seed from clock
thrust_factors = 1 + (rand(nPoints, nTrials)*2 - 1) * 0.15; % in [0.85,1.15]
t_factors = 1 + (rand(nPoints, nTrials)*2 - 1) * 0.13;      % in [0.87,1.13]

% Apply multiplicative perturbations (vectorized)
thrust_trials = orig_thrust .* thrust_factors;
t_trials = orig_t .* t_factors;




% Optionally store as cell array of tables (one table per trial) for downstream use
trialTables = cell(nTrials,1);
for k = 1:nTrials
    trialTables{k} = table(t_trials(:,k), thrust_trials(:,k), ...
        'VariableNames', {tName, thrustName});
end
% assume variables 'thrust' and 't' are 27x1 tables or timetable columns in workspace
% convert to arrays if they are tables
if istable(thrust)
    thrust_vals = thrust{:,1};
else
    thrust_vals = thrust(:);
end
if istable(t)
    t_vals = t{:,1};
else
    t_vals = t(:);
end

% validate sizes
if numel(thrust_vals)~=27 || numel(t_vals)~=27
    error('Expected thrust and t to be 27x1. Found sizes %d and %d.', numel(thrust_vals), numel(t_vals));
end

% create modified thrust arrays
thrust_plus15 = thrust_vals * 1.15;
thrust_plus13 = thrust_vals * 1.13;

% create tables preserving original variable names if available
thrustName = 'Thrust';
tName = 'Time';
if istable(thrust)
    thrustName = thrust.Properties.VariableNames{1};
end
if istable(t)
    tName = t.Properties.VariableNames{1};
end

tbl_plus15 = table(t_vals, thrust_plus15, 'VariableNames', {tName, [thrustName '_plus15']});
tbl_plus13 = table(t_vals, thrust_plus13, 'VariableNames', {tName, [thrustName '_plus13']});