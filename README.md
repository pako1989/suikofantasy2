# L'Altra Riva

Secondo capitolo di Suikofantasy: un JRPG in Godot 4.8 con personaggi in pixel in un mondo 3D.
Questa è la **prova giocabile**: il villaggio di Santa Chiglia, il fondale durante la bassa marea e una battaglia. Niente anticipazioni sulla storia.

## Giocare

- **Android**: apri l'APK e consenti l'installazione. Per ora non è pubblicato qui: si crea con `strumenti/apk.sh`. Gli aggiornamenti si installano sopra la versione precedente.
- **Comandi**: leva a sinistra e pulsanti sullo schermo; oppure frecce/WASD, E per agire, Esc per il menu; oppure un controller.

## Com'è fatto

| Cartella | Contenuto |
| --- | --- |
| `regole/` | Le regole della battaglia, senza grafica |
| `battaglia/` | La battaglia in scena |
| `mondo/` | Luoghi, personaggi e costruzione del mondo 3D |
| `ui/`, `auto/` | Interfaccia, salvataggio, suoni, opzioni |
| `dati/` | Dialoghi e numeri della battaglia |
| `test/` | Prove automatiche |
| `strumenti/` | Programmi che disegnano sprite e trame e creano musica ed effetti |

Sprite, mondo, musica ed effetti nascono dal codice in `strumenti/`. I ritratti in `arte/ritratti/` sono stati generati con Gemini e poi ritagliati. I caratteri sono Alegreya e Alegreya Sans (licenza OFL, `ui/OFL.txt`).

## Prove

```
godot --headless --path . --import
godot --headless --path . --script res://test/prove.gd                 # regole
godot --headless --path . res://test/controlli.tscn       # salvataggi, audio, shader, dialoghi, finestre
godot --headless --path . --fixed-fps 30 res://test/giro.tscn          # partita intera, con tocchi sullo schermo
```

## APK

`strumenti/apk.sh` crea `build/altra-riva.apk`. Servono i modelli di esportazione di Godot 4.8, JDK 17, l'SDK Android e la chiave di firma, che non sta nella repo. La chiave deve restare sempre la stessa: se cambia, Android rifiuta l'aggiornamento.
A ogni uscita aumentare `version/code` e `version/name` in `export_presets.cfg` e `config/version` in `project.godot`.
