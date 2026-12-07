# Ochin NAM Release Notes

## Next release — based on PiPedal 2.0.111

### Added

- Relative MIDI encoder mode for Dial control bindings.
- Relative CC protocol: 63 increments the parameter and 65 decrements it.
- Configurable MIDI CC number for relative encoder bindings.
- Parameter adjustment in 0.1% normalized-range steps.
- Boundary clamping and linear/logarithmic parameter scaling.

### Improved

- Updated the MIDI binding interface to explain the supported relative
  CC values and their behavior.

### Configuration and security

- PiPedal upstream automatic update checks are disabled in the Ochin NAM
  build.
- Automatic updates require a separate Ochin release and signing
  infrastructure.

### Existing Ochin NAM audio support

- Separate ALSA capture and playback PCM devices.
- Individual ALSA PCM device enumeration.
- Custom PCM1864 ADC and PCM5242 DAC I2S audio interface support.

### Compatibility notes

- The relative encoder decoder recognizes only CC values 63 and 65.
- Other relative MIDI encoding schemes and acceleration are not supported.
- Host-side MIDI handling has been tested.
- Full hardware integration with the Ochin STM32 controls firmware
  requires separate validation.
