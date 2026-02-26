%% 1. ROBUST DATA CONVERSION
% This section forces your data into a standard numeric matrix regardless of its original type.

% Handle Thrust Data
if istable(thrust_trials)
    T_mat = T_trials{:, :}; 
elseif iscell(T_trials)
    T_mat = cell2mat(T_trials);
elseif isstruct(T_trials)
    fields = fieldnames(T_trials);
    T_mat = T_trials.(fields{1});
else
    T_mat = double(T_trials); % Cast to double just in case it's integers
end

% Handle Time Data
if istable(Time)
    t_mat = Time{:, :}; 
elseif iscell(Time)
    t_mat = cell2mat(Time);
elseif isstruct(Time)
    fields = fieldnames(Time);
    t_mat = Time.(fields{1});
else
    t_mat = double(Time);
end

%% 2. ORIENTATION CHECK
% We need 27 rows (time points) and 1000 columns (trials).
% If it's 1000x27, we transpose it.
if size(T_mat, 1) == 1000 && size(T_mat, 2) == 27
    T_mat = T_mat';
    t_mat = t_mat';
end

[numPoints, numTrials] = size(T_mat);
fprintf('Confirmed: %d time points and %d trials.\n', numPoints, numTrials);

%% 3. INTERPOLATION SETUP
% Create a master time vector from the absolute start to the absolute end.
commonTime = linspace(min(t_mat(:)), max(t_mat(:)), 500);
interpolatedThrust = zeros(length(commonTime), numTrials);

%% 4. THE INTERPOLATION LOOP
for i = 1:numTrials
    currentT = t_mat(:, i);
    currentF = T_mat(:, i);
    
    % Data Cleaning: interp1 fails if time points are not unique or are sorted wrong
    [t_unique, idx] = unique(currentT);
    f_unique = currentF(idx);
    
    % Interpolate onto the common grid
    % 'pchip' keeps the curves smooth; '0' fills values outside the time range
    interpolatedThrust(:, i) = interp1(t_unique, f_unique, commonTime, 'pchip', 0);
end

%% 5. VISUALIZATION
figure('Color', 'w');
hold on;

% Plot individual trials in a faint gray to show the "envelope"
plot(commonTime, interpolatedThrust, 'Color', [0.8 0.8 0.8, 0.3], 'HandleVisibility', 'off');

% Plot the Mean (Average) Thrust in Bold Red
plot(commonTime, mean(interpolatedThrust, 2), 'r', 'LineWidth', 2.5, 'DisplayName', 'Mean Thrust');

grid on;
xlabel('Time (s)');
ylabel('Thrust Force (N)');
title(sprintf('Interpolated Results of %d Trials', numTrials));
legend('Location', 'best');