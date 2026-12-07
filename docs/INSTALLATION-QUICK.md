# Ochin NAM – procedura rapida di installazione

Questa guida riassume la replica dell'interfaccia audio Ochin NAM su Raspberry Pi Compute Module 4 con Raspberry Pi OS e PiPedal 2.0.111.

## 1. Prerequisiti

- Raspberry Pi Compute Module 4 e carrier Ochin NAM.
- Raspberry Pi OS a 64 bit, con kernel che includa il supporto ASoC per `ti,pcm1864`, `ti,pcm5242`, `simple-audio-card` e I²S BCM2711.
- Sorgenti PiPedal 2.0.111.
- Toolchain di compilazione PiPedal e Device Tree Compiler (`dtc`).
- Interfaccia I²C abilitata.

La procedura è stata verificata sul sistema del progetto con kernel `6.18.50+rpt-rpi-v8` e PiPedal `2.0.111`. Su altre versioni possono essere necessari adattamenti.

## 2. Installare e abilitare l'overlay

Dal repository PiPedal, copiare il sorgente:

```bash
sudo install -D -m 0644 hardware/ochin-nam/device-tree/ochin-codecs-overlay.dts \
  /boot/firmware/overlays/ochin-codecs-overlay.dts
```

Compilare l'overlay:

```bash
sudo dtc -@ -I dts -O dtb \
  -o /boot/firmware/overlays/ochin-codecs.dtbo \
  /boot/firmware/overlays/ochin-codecs-overlay.dts
```

Abilitare I²C e overlay in `/boot/firmware/config.txt`:

```ini
dtparam=i2c_arm=on
dtoverlay=ochin-codecs
```

La configurazione verificata sul sistema di riferimento contiene anche `dtparam=audio=on`. Non modificarla automaticamente: valutare eventuali conflitti solo se emergono problemi audio.

Riavviare:

```bash
sudo reboot
```

## 2.1 Installazione automatizzata e diagnostica

Il repository include lo script `scripts/install-ochin-nam.sh`, che automatizza l'installazione dell'overlay Device Tree.

Dalla directory principale del repository eseguire:

```bash
sudo ./scripts/install-ochin-nam.sh
```

Lo script:
- compila e installa l'overlay Device Tree;
- salva una copia dell'overlay precedente, se presente;
- verifica `config.txt` e aggiunge le direttive mancanti;
- salva una copia di `config.txt` prima di modificarlo.

Al termine dell'installazione riavviare il sistema:

```bash
sudo reboot
```

### Modalità diagnostica

Dopo il riavvio, eseguire:

```bash
sudo ./scripts/install-ochin-nam.sh --check
```

La modalità diagnostica non modifica i file di sistema. Controlla I2C, schede ALSA e dispositivi di playback e capture.

Nella scansione I2C, `UU` agli indirizzi `0x4a` e `0x4d` indica che i codec sono già gestiti dai driver del kernel: è normale.

Lo script non installa i driver kernel, non compila PiPedal e non configura la selezione degli oscillatori MCLK del PCM5242.

## 3. Verificare I²C e ALSA

Dopo il riavvio:

```bash
sudo i2cdetect -y 1
```

Devono essere visibili, se i collegamenti e gli indirizzi hardware sono corretti, i dispositivi agli indirizzi `0x4a` (PCM1864) e `0x4d` (PCM5242).

Controllare le schede ALSA:

```bash
cat /proc/asound/cards
aplay -l
arecord -l
```

La scheda deve comparire con il nome `Ochin NAM`. Nell'installazione di riferimento PiPedal elencava:

```text
hw:NAM
hw:NAM,1
```

I due endpoint rappresentano i link PCM separati definiti nell'overlay: playback e capture. Non assumere che gli indici numerici della scheda siano sempre uguali: possono cambiare in base alle altre schede audio presenti.

## 4. Compilare e installare PiPedal modificato

Applicare la patch del progetto alla versione PiPedal compatibile (vedere `docs/patches/README.md`), quindi compilare secondo le istruzioni upstream di PiPedal.

Nel progetto verificato è stato prodotto:

```text
pipedal_2.0.111_arm64.deb
```

Installare il pacchetto creato, ad esempio:

```bash
sudo apt install ./build/pipedal_2.0.111_arm64.deb
```

Adeguare il percorso al punto in cui è stato generato il pacchetto.

## 5. Verifica in PiPedal

- Aprire la configurazione audio di PiPedal.
- Selezionare `Ochin NAM` come dispositivo di ingresso e uscita, scegliendo gli endpoint corretti.
- Verificare che capture e playback siano disponibili.
- Eseguire un test audio a basso volume prima di collegare un amplificatore o uno speaker.

Nel sistema di riferimento, il test di enumerazione mostrava `hw:NAM` e `hw:NAM,1`.

## 6. Limiti e punti da completare

- Il controllo dei segnali GPIO3 e GPIO6 del PCM5242 per abilitare gli oscillatori MCLK da 24,576 MHz e 22,5792 MHz non è incluso nell'overlay attuale.
- I GPIO3/GPIO6 del PCM5242 non devono essere considerati gestiti automaticamente dal driver sulla base di questa documentazione.
- La configurazione MCLK e la gestione delle frequenze di campionamento richiedono una verifica hardware/software dedicata.
- Verificare sempre alimentazioni, livelli logici, clock e cablaggio sulla revisione effettiva della scheda.

Per la spiegazione dei singoli nodi e delle modifiche al codice, vedere `docs/hardware/ochin-nam-audio-interface.md` e `docs/development/pipedal-integration.md`.
