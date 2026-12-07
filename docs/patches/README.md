# Patch PiPedal Ochin NAM

La patch di integrazione è stata generata dal commit:

`4a0da725b18b8d6499f78c1c0d2dba7d34008f61`

Nome originale nell'archivio di recupero:

`0001-Add-Ochin-NAM-audio-interface-support.patch`

La patch contiene le modifiche ai sei file descritte in `../development/pipedal-integration.md`.

## Recupero dal backup dello sviluppatore

Sul sistema di sviluppo originale:

```bash
cp /home/flavio/ochin-nam-backup/0001-Add-Ochin-NAM-audio-interface-support.patch \
  /home/flavio/pipedal-2.0.111/docs/patches/
```

## Applicazione a una base compatibile

La patch è stata prodotta con `git format-patch`; applicarla con `git am` a una copia pulita della base PiPedal corrispondente:

```bash
git am docs/patches/0001-Add-Ochin-NAM-audio-interface-support.patch
```

Prima dell'applicazione controllare la versione/base e lo stato pulito del repository. Non applicare la patch a un tree che contiene già le stesse modifiche.
