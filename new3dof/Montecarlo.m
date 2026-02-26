% Initial Data (Placeholder for your 27x1 vectors)
% t_data = ... 
% T_data = ...

% Simulation Parameters
num_sims = 50;          % Number of Monte Carlo iterations
thrust_var = 0.13;      % +/- 13%
time_var = 0.15;        % +/- 15%

% Pre-allocate a common time base for interpolation (0 to max expected time)
max_t_limit = max(t_data) * (1 + time_var);
t_common = linspace(0, max_t_limit, 200); 
all_thrust_curves = zeros(num_sims, length(t_common));

figure; hold on; grid on;

for i = 1:num_sims
    % 1. Generate random scaling factors (Uniform Distribution)
    % Formula: (rand*2 - 1) gives a range of [-1, 1]
    f_thrust = 1 + (2*rand - 1) * thrust_var;
    f_time = 1 + (2*rand - 1) * time_var;
    
    % 2. Apply fluctuations
    t_sim = t_data * f_time;
    T_sim = T_data * f_thrust;
    
    % 3. Interpolate onto the common time base
    % We use 'linear' interpolation and set values outside the range to 0
    T_interp = interp1(t_sim, T_sim, t_common, 'linear', 0);
    all_thrust_curves(i, :) = T_interp;
    
    % 4. Plot individual iteration
    plot(t_common, T_interp, 'Color', [0.7 0.7 0.7, 0.5], 'LineWidth', 0.5);
end

% Plot original data for comparison
plot(t_data, T_data, 'r', 'LineWidth', 2, 'DisplayName', 'Nominal Thrust');

xlabel('Time (s)');
ylabel('Thrust (N)');
title('Monte Carlo Simulation: Solid Rocket Motor Thrust Curves');
legend('Simulated Variances', 'Nominal');

t_matrix = t_common;
T_matrix = all_thrust_curves; 
save('montecarlo_thrust.mat', 't_matrix', 'T_matrix');