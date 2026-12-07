# PiPedal Ochin NAM

A custom Raspberry Pi-based guitar amplifier platform built around PiPedal, with dedicated audio hardware and support for Neural Amp Modeler (NAM).

## Project overview

PiPedal Ochin NAM integrates a custom audio interface with Raspberry Pi Compute Module 4 and PiPedal.

The project extends PiPedal to support separate ALSA capture and playback PCM devices, allowing independent ADC and DAC devices to operate together as a full-duplex audio interface.

## Hardware

- Raspberry Pi Compute Module 4
- PCM1864 ADC for audio input
- PCM5242 DAC for audio output
- I2S digital audio interface
- Custom Ochin carrier board

## Software modifications

Based on PiPedal 2.0.111.

- Separate ALSA input and output devices.
- Individual ALSA PCM device enumeration.
- Support for the custom I2S audio interface in the device selector.
- Relative MIDI CC encoder support for Dial bindings.

## ALSA configuration

| Function | ALSA device |
|---|---|
| Input / ADC | `hw:NAM` |
| Output / DAC | `hw:NAM,1` |

Full-duplex input and output operation has been tested.

## Development roadmap

- [x] PCM1864 and PCM5242 integration
- [x] Full-duplex audio operation
- [x] Separate ALSA input/output device support
- [x] ALSA PCM enumeration
- [ ] Device Tree overlay documentation
- [x] Relative MIDI encoder support
- [ ] Hardware controls integration
- [ ] Installation guide

## Credits

Based on PiPedal by Robin E. Davies.

Ochin NAM hardware and software integration by ochin-space.
