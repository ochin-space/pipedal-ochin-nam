# Integrazione software PiPedal – Ochin NAM

## 1. Versione di riferimento e repository

- Base software: PiPedal `2.0.111`.
- Commit delle modifiche Ochin NAM: `4a0da725b18b8d6499f78c1c0d2dba7d34008f61`.
- Messaggio: `Add Ochin NAM audio interface support`.
- Repository del progetto: <https://github.com/ochin-space/pipedal-ochin-nam>.

Il repository GitHub è stato inizialmente pubblicato con un branch autonomo `main`, creato dal tree del commit di integrazione. Questa pubblicazione non conserva la cronologia upstream completa di PiPedal. Per contribuire a monte, occorre applicare la patch a una copia completa e compatibile del repository ufficiale e preparare una Pull Request separata.

## 2. File modificati

Il commit contiene sei file:

| File | Modifica |
|---|---|
| `hardware/ochin-nam/device-tree/ochin-codecs-overlay.dts` | Nuovo overlay con PCM1864, PCM5242, I²S e simple-card |
| `src/PiPedalAlsa.cpp` | Enumerazione PCM con subdevice esplicito |
| `src/AlsaDriver.cpp` | Apertura separata dei dispositivi ALSA di playback e capture |
| `PiPedalCommon/src/AlsaSequencer.cpp` | Tipo `std::lock_guard<std::mutex>` esplicitato |
| `vite/src/pipedal/AudioDeviceDialog.tsx` | Il filtro non nasconde più i dispositivi `bcm2835`; continua a filtrare HDMI |
| `README.md` | Presentazione del fork/progetto Ochin NAM |

## 3. Dettaglio delle modifiche C++

### `src/PiPedalAlsa.cpp`

Durante l'enumerazione viene costruito il nome PCM:

```cpp
std::string pcmDevice =
    cardId + "," + std::to_string(procAlsaDevice.subdeviceId);
```

L'identificativo ALSA mostrato viene completato con `,subdeviceId` quando il subdevice è maggiore di zero. Le prove di apertura per capture e playback usano `pcmDevice`, anziché il solo `cardId`.

Scopo: riconoscere e verificare endpoint PCM specifici quando una scheda espone più device/subdevice.

### `src/AlsaDriver.cpp`

La precedente variabile unica `alsaDeviceName`, ricavata da `GetAlsaInputDevice()`, viene sostituita da due nomi:

```cpp
std::string inputDeviceName = jackServerSettings.GetAlsaInputDevice();
std::string outputDeviceName = jackServerSettings.GetAlsaOutputDevice();
```

L'handle playback viene aperto con `outputDeviceName` e `SND_PCM_STREAM_PLAYBACK`; l'handle capture con `inputDeviceName` e `SND_PCM_STREAM_CAPTURE`. Anche il messaggio di errore playback usa il nome dell'uscita.

Scopo: non assumere che ingresso e uscita condividano lo stesso endpoint ALSA.

### `PiPedalCommon/src/AlsaSequencer.cpp`

Due lock guard passano dalla forma dedotta:

```cpp
std::lock_guard lock { connectionsMutex};
```

alla forma esplicita:

```cpp
std::lock_guard<std::mutex> lock(connectionsMutex);
```

La protezione tramite mutex non cambia; viene esplicitato il tipo del lock guard.

### `vite/src/pipedal/AudioDeviceDialog.tsx`

Il filtro continua a escludere i dispositivi il cui nome contiene `hdmi`, ma non esclude più quelli che contengono `bcm2835`. Questo evita di nascondere a priori dispositivi Raspberry Pi che possono essere utilizzabili.

## 4. Patch

La patch binaria generata dal commit è conservata nell'archivio di backup:

```text
/home/flavio/ochin-nam-backup/0001-Add-Ochin-NAM-audio-interface-support.patch
```

Dimensione registrata: 21.817 byte.

La patch è stata verificata sul repository originale con:

```bash
git apply --reverse --check \
  /home/flavio/ochin-nam-backup/0001-Add-Ochin-NAM-audio-interface-support.patch
```

Il controllo inverso senza errori conferma che la patch corrisponde alle modifiche presenti nel commit locale. Per applicarla a una base pulita della stessa versione:

```bash
git am 0001-Add-Ochin-NAM-audio-interface-support.patch
```

`git am` è adatto alla patch generata con `git format-patch`. Verificare che la base sia il parent previsto e che non siano già presenti le modifiche.

## 5. Build e installazione

La build di riferimento ha prodotto il pacchetto:

```text
pipedal_2.0.111_arm64.deb
```

La copia di rilascio conservata nel backup è:

```text
/home/flavio/ochin-nam-backup/release/pipedal_2.0.111_arm64.deb
```

Metadati verificati:
- Package: `pipedal`
- Version: `2.0.111`
- Architecture: `arm64`

Installazione del pacchetto costruito:

```bash
sudo apt install ./build/pipedal_2.0.111_arm64.deb
```

La procedura completa di compilazione dipende dalle dipendenze e dalle istruzioni della release PiPedal 2.0.111; fare riferimento alle istruzioni upstream per predisporre l'ambiente.

## 6. Verifiche funzionali eseguite

Sul sistema di riferimento:
- overlay caricato da `/boot/firmware/config.txt`;
- scheda ALSA visibile con nome `Ochin NAM`;
- `pipedal_latency_test --list` ha mostrato `hw:NAM` e `hw:NAM,1`;
- i due endpoint sono stati selezionabili nella configurazione audio PiPedal;
- il test iniziale ha richiesto la correzione della gestione dei dispositivi PCM e della separazione input/output.

Non usare la sola presenza della scheda come prova di audio funzionante: verificare separatamente capture, playback, sample rate e stabilità del flusso.

## 7. Attività non comprese nel commit

- Controllo dei GPIO3/GPIO6 del PCM5242 per gli oscillatori MCLK.
- Eventuale gestione automatica del clock in funzione del sample rate.
- Test di compatibilità con altre versioni di kernel, PiPedal e revisioni hardware.
- Preparazione di una Pull Request upstream su una cronologia Git completa.

## 8. Ripristino e tracciabilità

L'archivio di recupero creato durante lo sviluppo contiene:
- patch `format-patch`;
- file originali pre-modifica;
- pacchetto `.deb` funzionante;
- `RECOVERY.txt` e `RELEASE.txt`.

Conservare l'archivio esternamente al Raspberry Pi. Non confondere la patch con un backup completo del repository: per ricostruire la cronologia Git originale occorre conservare anche il repository locale o clonare nuovamente la base upstream.
