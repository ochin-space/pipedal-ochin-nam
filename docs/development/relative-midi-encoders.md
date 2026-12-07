# Relative MIDI encoder support

PiPedal Ochin NAM supports relative MIDI CC messages for Dial control
bindings. This mode is intended for incremental controls such as rotary
encoders: each message changes the current parameter value instead of
setting an absolute value.

## Configuration

1. Open the MIDI binding configuration.
2. Select a Dial control binding.
3. Select `Relative encoder` as the control type.
4. Configure the MIDI Control Change number transmitted by the encoder.

The `Relative encoder` option is available for Dial control bindings.

## Supported MIDI protocol

The decoder recognizes the following two MIDI CC values:

| MIDI CC value | Action |
|---|---|
| 63 | Increase by one step |
| 65 | Decrease by one step |
| All other values | Ignored |

This is a specific relative encoder protocol. Generic relative MIDI
encodings and acceleration are not currently implemented.

## Parameter adjustment

Each encoder step changes the parameter by 0.001 (0.1%) of its normalized
range.

The normalized value is clamped between 0.0 and 1.0, preventing the
parameter from moving beyond its minimum or maximum value.

- Linear parameters use linear normalization.
- Logarithmic parameters use logarithmic normalization when their minimum
  and maximum values are valid and positive.
- The normalized value is converted back to the parameter's actual range.

The existing absolute MIDI control behavior is unchanged when the
`Relative encoder` mode is not selected.

## Compatibility and validation

The decoder implements the relative CC protocol used by the Ochin encoder
test script: value 63 for increase and value 65 for decrease.

The host-side MIDI handling and parameter adjustment have been tested.
Full hardware integration with the Ochin STM32 controls firmware should
be validated separately.
