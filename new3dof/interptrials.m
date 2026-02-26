data = readmatrix('F10_thrust.csv');  
t_trials = data(:,1);  % Time values from modified files
T_trials = data(:,2);  % Thrust values from modified files

% Generate interpolation points
t_interp = linspace(min(t_trials), max(t_trials), 100);  

% Perform PCHIP interpolation
T_pchip = interp1(t_trials, T_trials, t_interp, 'pchip'); 

% Plot results
figure;
plot(t_trials, T_trials, 'ro', 'MarkerFaceColor', 'r', 'DisplayName', 'Original Data'); % Original data points
hold on;
plot(t_interp, T_pchip, 'b-', 'LineWidth', 1.5, 'DisplayName', 'PCHIP Interpolation'); % Interpolated curve
hold off;

% Labels and title
xlabel('Time (s)');
ylabel('Thrust (N)');
title('Thrust Curve Using PCHIP Interpolation');
legend('Location', 'Best');
grid on;

save('thrust_data1.mat', 't_trials', 'T_trials');