%% NI USB-6009 Continuous Data Logger with Real-Time Plot
% This script performs continuous data acquisition with live plotting
% Press Ctrl+C to stop acquisition

clear all; close all; clc;

%% Configuration Parameters
SAMPLE_RATE = 1000;         % Samples per second
ANALOG_CHANNELS = [0, 1];    % Analog input channels to use
BUFFER_SIZE = 5000;          % Number of samples to display
UPDATE_RATE = 0.1;           % Plot update interval in seconds
LOG_FILENAME = 'continuous_log.csv';

%% Initialize DAQ Session
fprintf('Initializing NI USB-6009...\n');

try
    daq_session = daq("ni");
    
    % Add analog input channels
    for ch = ANALOG_CHANNELS
        addinput(daq_session, "Dev1", sprintf("ai%d", ch), "Voltage");
    end
    
    % Set sample rate
    daq_session.Rate = SAMPLE_RATE;
    
    fprintf('DAQ initialized successfully!\n');
    fprintf('Sample Rate: %d Hz\n', daq_session.Rate);
    fprintf('Channels: %s\n', mat2str(ANALOG_CHANNELS));
    
catch ME
    error('Failed to initialize DAQ: %s', ME.message);
end

%% Prepare Real-Time Plot
figure('Name', 'Real-Time Data Logger', 'NumberTitle', 'off', ...
       'Position', [100, 100, 1200, 600]);

num_channels = length(ANALOG_CHANNELS);
plot_handles = zeros(num_channels, 1);
time_buffer = zeros(BUFFER_SIZE, 1);
data_buffer = zeros(BUFFER_SIZE, num_channels);

for i = 1:num_channels
    subplot(num_channels, 1, i);
    plot_handles(i) = plot(time_buffer, data_buffer(:, i), 'b-', 'LineWidth', 1.5);
    grid on;
    xlabel('Time (s)');
    ylabel('Voltage (V)');
    title(sprintf('AI%d (Real-Time)', ANALOG_CHANNELS(i)));
    ylim([-10, 10]); % Adjust based on your voltage range
end

drawnow;

%% Open Log File for Writing
fid = fopen(LOG_FILENAME, 'w');
% Write header
fprintf(fid, 'Time_s');
for ch = ANALOG_CHANNELS
    fprintf(fid, ',AI%d_V', ch);
end
fprintf(fid, '\n');

%% Continuous Acquisition Loop
fprintf('\nStarting continuous acquisition...\n');
fprintf('Press Ctrl+C to stop\n\n');

start_time = tic;
total_samples = 0;
last_update_time = 0;

try
    while true
        % Read a chunk of data
        samples_to_read = round(SAMPLE_RATE * UPDATE_RATE);
        [data, timestamps] = read(daq_session, samples_to_read, "OutputFormat", "Matrix");
        
        % Adjust timestamps relative to start
        current_time = toc(start_time);
        timestamps = current_time - flip(linspace(0, samples_to_read/SAMPLE_RATE, samples_to_read))';
        
        % Update buffers (circular buffer)
        num_new_samples = size(data, 1);
        if num_new_samples < BUFFER_SIZE
            time_buffer = [time_buffer(num_new_samples+1:end); timestamps];
            data_buffer = [data_buffer(num_new_samples+1:end, :); data];
        else
            time_buffer = timestamps(end-BUFFER_SIZE+1:end);
            data_buffer = data(end-BUFFER_SIZE+1:end, :);
        end
        
        % Update plots
        for i = 1:num_channels
            set(plot_handles(i), 'XData', time_buffer, 'YData', data_buffer(:, i));
            subplot(num_channels, 1, i);
            xlim([time_buffer(1), time_buffer(end)]);
        end
        drawnow limitrate;
        
        % Write data to log file
        for j = 1:num_new_samples
            fprintf(fid, '%.4f', timestamps(j));
            for i = 1:num_channels
                fprintf(fid, ',%.6f', data(j, i));
            end
            fprintf(fid, '\n');
        end
        
        % Update statistics display
        total_samples = total_samples + num_new_samples;
        if current_time - last_update_time >= 1.0
            fprintf('Time: %.1fs | Samples: %d | Rate: %.1f Hz\n', ...
                    current_time, total_samples, total_samples/current_time);
            last_update_time = current_time;
        end
    end
    
catch ME
    if strcmp(ME.identifier, 'MATLAB:interrupt')
        fprintf('\nAcquisition stopped by user.\n');
    else
        fprintf('\nError during acquisition: %s\n', ME.message);
    end
end

%% Clean Up
fclose(fid);
clear daq_session;

fprintf('\nData saved to: %s\n', LOG_FILENAME);
fprintf('Total samples collected: %d\n', total_samples);
fprintf('Total duration: %.2f seconds\n', toc(start_time));
fprintf('Average sample rate: %.2f Hz\n', total_samples/toc(start_time));
