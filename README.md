# NI USB-6009 Data Logging with MATLAB - Setup Guide

## Hardware Specifications

### NI USB-6009 Capabilities:
- **Analog Inputs**: 8 single-ended or 4 differential (AI0-AI7)
- **Analog Outputs**: 2 channels (AO0-AO1)
- **Digital I/O**: 12 lines
- **Sample Rate**: Up to 48 kS/s (shared across all analog channels)
- **Resolution**: 14-bit ADC
- **Voltage Ranges**: ±1V, ±2V, ±5V, ±10V, ±20V
- **Input Impedance**: >144 kΩ

## Software Requirements

### 1. Install NI-DAQmx Driver
Download from: https://www.ni.com/en-us/support/downloads/drivers/download.ni-daqmx.html
- Windows: NI-DAQmx 20.0 or later
- Minimum version for MATLAB compatibility: 9.0

### 2. MATLAB Requirements
- MATLAB R2020a or later recommended
- **Data Acquisition Toolbox** (required)

Check if toolbox is installed:
```matlab
ver('daq')
```

Install if needed:
```matlab
matlab.addons.install('Data Acquisition Toolbox')
```

## Connection Guide

### Analog Input Wiring:
```
USB-6009 Terminal    Connection
-----------------------------------
AI0 (Pin 2)         Signal +
AI0 GND (Pin 1)     Signal Ground
AI1 (Pin 5)         Signal +
AI1 GND (Pin 4)     Signal Ground
... and so on for AI2-AI7
```

### Common Sensor Connections:

**Voltage Sensor (0-10V):**
- Sensor (+) → AI0 (Pin 2)
- Sensor (-) → AI GND (Pin 1)

**Thermocouple (with signal conditioner):**
- Conditioner (+) → AI0 (Pin 2)
- Conditioner (-) → AI GND (Pin 1)

**Current Sensor (with shunt resistor):**
- Across shunt resistor → AI0 (+) and AI GND

## Quick Start Guide

### 1. Verify Hardware Connection
```matlab
% List all available devices
devices = daqlist("ni")

% Should show your USB-6009 as "Dev1" or similar
```

### 2. Test Single Reading
```matlab
% Create DAQ session
d = daq("ni");

% Add analog input channel 0
addinput(d, "Dev1", "ai0", "Voltage");

% Read one sample
data = read(d, 1)
```

### 3. Basic Data Acquisition
```matlab
% Configure sample rate
d.Rate = 1000; % 1000 Hz

% Acquire 5 seconds of data
[data, time] = read(d, seconds(5));

% Plot results
plot(time, data)
xlabel('Time (s)')
ylabel('Voltage (V)')
```

## Usage Examples

### Example 1: Single Channel, Short Duration
```matlab
d = daq("ni");
addinput(d, "Dev1", "ai0", "Voltage");
d.Rate = 1000;
data = read(d, seconds(1));
plot(data)
```

### Example 2: Multiple Channels
```matlab
d = daq("ni");
addinput(d, "Dev1", 0:3, "Voltage"); % AI0-AI3
d.Rate = 1000;
[data, time] = read(d, seconds(5));

% Plot all channels
figure;
plot(time, data)
legend('AI0', 'AI1', 'AI2', 'AI3')
```

### Example 3: Background Acquisition with Callback
```matlab
d = daq("ni");
addinput(d, "Dev1", "ai0", "Voltage");
d.Rate = 1000;

% Define callback function
function dataCapture(src, event)
    plot(event.TimeStamps, event.Data)
    drawnow
end

% Start background acquisition
start(d, "Duration", seconds(10))
```

## Troubleshooting

### Error: "No devices found"
**Solutions:**
1. Install NI-DAQmx drivers
2. Check USB connection
3. Run NI MAX (Measurement & Automation Explorer) to verify device
4. Restart MATLAB after driver installation

### Error: "Requested sample rate not supported"
**Solutions:**
1. USB-6009 max rate: 48,000 Hz (shared across all channels)
2. Effective rate per channel = 48000 / num_channels
3. Reduce sample rate or number of channels

### Error: "Device is already in use"
**Solutions:**
```matlab
% Clear all DAQ sessions
daqreset
clear all
```

### Noisy Data
**Solutions:**
1. Use twisted pair cables
2. Keep signal cables away from power cables
3. Use shielded cables with proper grounding
4. Reduce input voltage range for better resolution
5. Add hardware filtering if needed

### Grounding Issues
**Solutions:**
1. Ensure proper ground connection
2. Use differential inputs for noisy environments
3. Connect cable shields to device ground (not signal ground)

## Configuration Options

### Voltage Range Selection
```matlab
% Set input range (for better resolution with small signals)
ch = addinput(d, "Dev1", "ai0", "Voltage");
ch.Range = [-5, 5]; % Options: ±1V, ±2V, ±5V, ±10V, ±20V
```

### Terminal Configuration
```matlab
% For differential measurement
ch.TerminalConfig = 'Differential';

% For single-ended (default)
ch.TerminalConfig = 'SingleEnded';
```

## Performance Tips

1. **Sample Rate**: Keep at 1000 Hz or below for most applications
2. **Buffer Size**: Use appropriate buffer to prevent data loss
3. **File I/O**: Write to disk in chunks, not sample-by-sample
4. **Real-time Plotting**: Update plots at 5-10 Hz, not every sample
5. **Memory**: Pre-allocate arrays for large acquisitions

## Data Export Formats

### CSV (Most Compatible)
```matlab
writematrix([time, data], 'log.csv')
```

### MAT File (MATLAB Native)
```matlab
save('log.mat', 'time', 'data')
```

### Excel
```matlab
writematrix([time, data], 'log.xlsx')
```

## Useful Commands

```matlab
% List all NI devices
daqlist("ni")

% Get device info
devinfo = daqlist("ni")

% Reset all DAQ sessions
daqreset

% Check Data Acquisition Toolbox version
ver('daq')

% Get session properties
get(d)
```

## Additional Resources

- NI-DAQmx Documentation: https://www.ni.com/docs/
- MATLAB DAQ Toolbox: https://www.mathworks.com/help/daq/
- NI Community Forums: https://forums.ni.com/
- USB-6009 User Guide: Search "USB-6009 User Guide" on ni.com

## Support

For technical issues:
1. Check NI MAX (Measurement & Automation Explorer) - device should appear
2. Test with NI's test panels in MAX
3. Verify MATLAB has Data Acquisition Toolbox license
4. Check device driver compatibility with your MATLAB version
