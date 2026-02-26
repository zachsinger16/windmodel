% Monte Carlo Setup
model_name = 'windandmassmodelzs';
num_sims = 50;

% Create an array of simulation input objects
for i = 1:num_sims
    simIn(i) = Simulink.SimulationInput(model_name);
    
    % This tells each individual simulation what its 'current_run' index is
    simIn(i) = simIn(i).setVariable('current_run', i);
end

%% The "Pro Tip" Execution
% This replaces the standard sim() loop. 
% parsim will run these in parallel if you have the Parallel Computing Toolbox.
mc_results = parsim(simIn, 'ShowProgress', 'on');