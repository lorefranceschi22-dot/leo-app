# Motore vocale di LEO (solo PWA)

Riconoscimento vocale italiano sul dispositivo. L'audio non esce dal telefono.

| File | Origine | Licenza |
|---|---|---|
| `leo_voce.js` | scritto per LEO (nel repository) | come LEO |
| `vosk-0.0.8.js` | pacchetto npm `vosk-browser` 0.0.8, file `dist/vosk.js` | Apache-2.0 |
| `vosk-model-small-it-0.22.tar.gz` | `vosk-model-small-it-0.22.zip` di alphacephei.com/vosk/models, convertito in tar.gz con radice `model/` | Apache-2.0 |

I due file `vosk-*` non sono nel repository (sono grandi): vanno messi in questa
cartella prima di `tool/pubblica_web.ps1`, che li copia nel sito.

Controllo d'integrità del modello, fatto anche dall'app dopo il download:

- dimensione 49546181 byte
- SHA-256 `ceeabd7bf66c8a90a6780b54fb6d00ac766e182269fbc430b5d23a6b58cb7842`
