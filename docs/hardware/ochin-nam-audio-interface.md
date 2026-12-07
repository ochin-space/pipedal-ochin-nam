# Interfaccia audio Ochin NAM – descrizione tecnica

## 1. Architettura

L'interfaccia audio usa due codec I²C distinti collegati al controller I²S del BCM2711:

- **PCM1864**: convertitore analogico-digitale (ADC), usato per l'acquisizione audio.
- **PCM5242**: convertitore digitale-analogico (DAC), usato per la riproduzione audio.

Il Device Tree definisce una sola scheda ALSA chiamata `Ochin NAM`, composta da due DAI link distinti:

| Link | Direzione | CPU DAI | Codec DAI | Proprietà |
|---|---|---|---|---|
| 0 | Playback | BCM2711 I²S | PCM5242 | `playback-only` |
| 1 | Capture | BCM2711 I²S | PCM1864 | `capture-only` |

In entrambi i link il Raspberry Pi è dichiarato master del bit clock e del frame clock. Il formato seriale è `i2s`.

## 2. Bus e collegamenti

### I²C

L'overlay usa `&i2c1`, corrispondente al bus I²C del Raspberry Pi abilitato come `i2c_arm` (normalmente `/dev/i2c-1`):

| Componente | Indirizzo |
|---|---:|
| PCM1864 | `0x4a` |
| PCM5242 | `0x4d` |

Il rilevamento I²C conferma la presenza elettrica e la risposta all'indirizzo, ma non dimostra da solo che il driver ALSA/ASoC sia stato associato correttamente.

### I²S

Il nodo `&i2s` viene abilitato e usato da entrambi i DAI link. Nel progetto CM4 i segnali BCM2711 indicati sono:

| Segnale | GPIO BCM |
|---|---:|
| BCLK | GPIO18 |
| LRCK / FS | GPIO19 |
| DIN verso Raspberry Pi | GPIO20 |
| DOUT dal Raspberry Pi | GPIO21 |

Verificare sempre la direzione dei segnali rispetto al codec e lo schema elettrico della revisione hardware utilizzata.

## 3. Analisi dell'overlay Device Tree

File: `hardware/ochin-nam/device-tree/ochin-codecs-overlay.dts`

### Header e compatibilità

```dts
/dts-v1/;
/plugin/;

/ {
    compatible = "brcm,bcm2711";
};
```

È un overlay per la piattaforma BCM2711, usata dal Compute Module 4.

### Regolatore fisso 3,3 V

`fragment@0` crea un `regulator-fixed` denominato `ochin-3v3-always-on`, con tensione minima e massima a 3.300.000 µV e proprietà `regulator-always-on` e `regulator-boot-on`.

Questo nodo descrive al kernel una linea 3,3 V sempre presente; non pilota un enable GPIO e non sostituisce la verifica elettrica della linea sul circuito.

### Codec PCM1864 e PCM5242

`fragment@1` abilita `&i2c1` e dichiara:

- `audio-codec@4a`, compatibile `ti,pcm1864`, indirizzo `0x4a`, con alimentazioni `avdd`, `dvdd` e `iovdd` riferite al regolatore.
- `audio-codec@4d`, compatibile `ti,pcm5242`, indirizzo `0x4d`, con alimentazioni `AVDD`, `DVDD` e `CPVDD`.

I nomi delle proprietà del PCM5242 sono intenzionalmente maiuscoli nel sorgente, in accordo con il binding utilizzato durante l'integrazione.

Entrambi i nodi dichiarano `#sound-dai-cells = <0>` per essere referenziati dai DAI link.

### Controller I²S

`fragment@2` abilita `&i2s`. Il driver CPU DAI del controller deve essere disponibile nel kernel.

### Scheda audio simple-card

`fragment@3` crea il nodo `sound` con:

```dts
compatible = "simple-audio-card";
simple-audio-card,name = "Ochin NAM";
```

Il primo DAI link è playback-only e collega il CPU DAI I²S al PCM5242. Il secondo è capture-only e collega lo stesso CPU DAI al PCM1864.

Questa struttura descrive una scheda logica unica, ma con due PCM device ALSA separati. La numerazione effettiva delle card ALSA dipende dall'ordine con cui il sistema registra le schede.

## 4. Clock e MCLK: attenzione

La configurazione dell'overlay non contiene una proprietà `clocks`/`mclk-fs` esplicita né una gestione dei GPIO del PCM5242 per la selezione degli oscillatori.

Sulla scheda del progetto sono presenti due oscillatori MCLK, nominalmente 24,576 MHz e 22,5792 MHz. Le linee GPIO3 e GPIO6 del PCM5242 sono state individuate come segnali di abilitazione dei rispettivi oscillatori; sul prototipo descritto sono presenti pull-down da 10 kΩ. Il loro controllo software resta un'attività separata e non è implementato dall'overlay riportato qui.

Non dedurre che il supporto base dei codec configuri automaticamente il clock corretto per ogni sample rate. Per una nuova revisione verificare con oscilloscopio/analizzatore logico MCLK, BCLK e LRCK, oltre alla configurazione effettiva dei registri codec.

## 5. Caricamento dell'overlay

La configurazione osservata in `/boot/firmware/config.txt` è:

```ini
dtparam=audio=on
dtparam=i2c_arm=on
dtoverlay=ochin-codecs
```

Il file compilato deve chiamarsi:

```text
/boot/firmware/overlays/ochin-codecs.dtbo
```

Il nome indicato in `dtoverlay=` corrisponde al nome del file `.dtbo` senza estensione.

Comandi di compilazione:

```bash
sudo dtc -@ -I dts -O dtb \
  -o /boot/firmware/overlays/ochin-codecs.dtbo \
  hardware/ochin-nam/device-tree/ochin-codecs-overlay.dts
```

Dopo aver modificato `config.txt` o installato un nuovo overlay, riavviare il sistema.

## 6. Diagnostica

```bash
sudo i2cdetect -y 1
cat /proc/asound/cards
aplay -l
arecord -l
dmesg | grep -Ei 'pcm186|pcm512|pcm524|simple-card|i2s|asoc'
```

Se I²C vede i codec ma ALSA non crea la scheda, controllare:
1. compatibilità e stato dei nodi nel Device Tree effettivo;
2. disponibilità dei moduli/driver ASoC;
3. associazione del controller I²S;
4. errori di probe e regolatori nei log del kernel;
5. corrispondenza tra indirizzi I²C configurati e strap hardware.

Se la scheda esiste ma un flusso non funziona, controllare il DAI link corrispondente, la direzione I²S, i clock e la configurazione del codec.

## 7. Stato documentato

La configurazione di riferimento ha mostrato una scheda ALSA `Ochin NAM` e il tool `pipedal_latency_test --list` ha elencato `hw:NAM` e `hw:NAM,1`. Il sistema di riferimento usava Raspberry Pi OS a 64 bit, kernel `6.18.50+rpt-rpi-v8` e PiPedal 2.0.111.
