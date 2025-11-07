%% NI USB-6009 Data Logger
% This script demonstrates data acquisition and logging using NI USB-6009
% Compatible with MATLAB's Data Acquisition Toolbox

clear all; close all; clc;

%% Configuration Parameters
SAMPLE_RATE = 1000;        % Samples per second (max 48kS/s for USB-6009)
DURATION = 10;              % Duration in seconds
ANALOG_CHANNELS = [0, 1];   % Analog input channels to use (0-7 available)
LOG_FILENAME = 'daq_log.csv'; % Output file name

%% Step 1: Create DAQ Session
try
    % Create a DataAcquisition object
    daq_session = daq("ni");
    
    % Display available devices
    devices = daqlist("ni");
    disp('Available NI Devices:');
    disp(devices);
    
catch ME
    error('Error creating DAQ session. Make sure NI-DAQmx drivers are installed.\nError: %s', ME.message);
end

%% Step 2: Add Analog Input Channels
% USB-6009 has 8 analog inputs (AI0-AI7)
% Voltage ranges: ±1V, ±2V, ±5V, ±10V, ±20V

for ch = ANALOG_CHANNELS
    % Add analog input channel
    % Syntax: addinput(daq, DeviceID, ChannelID, MeasurementType)
    addinput(daq_session, "Dev1", sprintf("ai%d", ch), "Voltage");
end

% Configure channels
daq_session.Rate = SAMPLE_RATE;

fprintf('DAQ Session Configured:\n');
fprintf('  Sample Rate: %d Hz\n', daq_session.Rate);
fprintf('  Number of Channels: %d\n', length(ANALOG_CHANNELS));
fprintf('  Duration: %d seconds\n', DURATION);
fprintf('  Total Samples: %d\n', SAMPLE_RATE * DURATION);

%% Step 3: Acquire Data
fprintf('\nStarting data acquisition...\n');

try
    % Read data for specified duration
    % data will be a matrix with columns for each channel
    [data, timestamps] = read(daq_session, seconds(DURATION));
    
    fprintf('Data acquisition complete!\n');
    fprintf('  Samples collected: %d\n', size(data, 1));
    
catch ME
    error('Error during data acquisition: %s', ME.message);
end

%% Step 4: Save Data to File
fprintf('\nSaving data to %s...\n', LOG_FILENAME);

% Create table with timestamps and channel data
data_table = array2table([timestamps, data]);

% Create column names
col_names = {'Time_s'};
for ch = ANALOG_CHANNELS
    col_names{end+1} = sprintf('AI%d_V', ch);
end
data_table.Properties.VariableNames = col_names;

% Write to CSV file
writetable(data_table, LOG_FILENAME);
fprintf('Data saved successfully!\n');

%% Step 5: Plot the Data
fprintf('\nGenerating plots...\n');

figure('Name', 'NI USB-6009 Data Logger', 'NumberTitle', 'off', 'Position', [100, 100, 1000, 600]);

for i = 1:length(ANALOG_CHANNELS)
    subplot(length(ANALOG_CHANNELS), 1, i);
    plot(timestamps, data(:, i), 'LineWidth', 1.5);
    grid on;
    xlabel('Time (s)');
    ylabel('Voltage (V)');
    title(sprintf('Analog Input Channel AI%d', ANALOG_CHANNELS(i)));
end

%% Step 6: Display Statistics
fprintf('\n=== Data Statistics ===\n');
for i = 1:length(ANALOG_CHANNELS)
    fprintf('Channel AI%d:\n', ANALOG_CHANNELS(i));
    fprintf('  Mean: %.4f V\n', mean(data(:, i)));
    fprintf('  Std Dev: %.4f V\n', std(data(:, i)));
    fprintf('  Min: %.4f V\n', min(data(:, i)));
    fprintf('  Max: %.4f V\n', max(data(:, i)));
    fprintf('\n');
end

%% Clean up
clear daq_session;
fprintf('DAQ session closed.\n');
