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

Based on [PiPedal v2.1.113](https://github.com/rerdavies/pipedal/releases/tag/v2.1.113).

- Separate ALSA input and output devices.
- Individual ALSA PCM device enumeration.
- Support for the custom I2S audio interface in the device selector.
- Relative MIDI CC encoder support for Dial bindings. CC values 63 and 65 increase and decrease the parameter by 0.1% of its normalized range. See the [encoder guide](docs/development/relative-midi-encoders.md).
- Automatic upstream updates are disabled to preserve the Ochin modifications.

## ALSA configuration

| Function | ALSA device |
|---|---|
| Input / ADC | `hw:NAM` |
| Output / DAC | `hw:NAM,1` |

Full-duplex operation was verified on PiPedal 2.0.111. Hardware validation on 2.1.113 is pending.

## Getting started

```bash
git clone --branch ochin/v2.1.113 --recurse-submodules https://github.com/ochin-space/pipedal-ochin-nam.git
cd pipedal-ochin-nam
```

Follow the [installation guide](docs/INSTALLATION-QUICK.md) for the audio overlay and PiPedal setup. The Ochin changes are already included in this branch. Skip the historical patch for 2.0.111.

See the [hardware notes](docs/hardware/ochin-nam-audio-interface.md) and [release notes](docs/OchinNAM-ReleaseNotes.md) for details.

## Credits

Based on PiPedal by Robin E. Davies.

Ochin NAM hardware and software integration by ochin-space.
