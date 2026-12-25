# L'Altra Riva

Secondo capitolo di Suikofantasy: un JRPG in Godot 4.8 con personaggi in pixel in un mondo 3D.
La versione 1.5.0 contiene **tutta la storia**: il prologo, i cinque capitoli e quattro finali. Ventiquattro luoghi, venticinque battaglie, due duelli, compagni da reclutare, perle da legare alle armi, lettere da trovare e il Diario con le mappe. Fra un capitolo e l'altro c'è un intermezzo a quadri, che si può saltare e rivedere. Niente anticipazioni sulla storia.

Dal titolo, in **Storie a parte**, si gioca **La strada di Iride**: lunga circa un capitolo, aperta a tutti, con un salvataggio suo. Otto luoghi, sei battaglie, compagni e musiche nuove.

## Giocare

- **Android**: apri l'APK e consenti l'installazione. Si scarica dal ramo [`scarica`](https://github.com/pako1989/suikofantasy2/tree/scarica). Gli aggiornamenti si installano sopra la versione precedente.
- **Comandi**: leva a sinistra e pulsanti sullo schermo; oppure frecce/WASD, E per agire, Esc per il menu; oppure un controller.

## Com'è fatto

| Cartella | Contenuto |
| --- | --- |
| `regole/` | Le regole della battaglia, senza grafica |
| `battaglia/` | La battaglia in scena |
| `mondo/` | Luoghi, personaggi e costruzione del mondo 3D |
| `ui/`, `auto/` | Interfaccia, salvataggio, suoni, opzioni |
| `dati/` | Dialoghi, Diario e numeri della battaglia (contengono la storia: meglio non leggerli prima di giocare) |
| `test/` | Prove automatiche |
| `strumenti/` | Programmi che disegnano sprite e trame e creano musica ed effetti |

Sprite, mondo, musica ed effetti nascono dal codice in `strumenti/`. I ritratti in `arte/ritratti/` sono stati generati con Gemini o con il modello Z-Anime (Apache 2.0) e poi ritagliati; espressioni e palpebre si ricavano con `strumenti/arte/umori.py` e `palpebre.py`. Le mappe in `arte/mappe/` sono i luoghi veri ripresi dall'alto e passati da `strumenti/arte/mappe.py`. I caratteri sono Alegreya e Alegreya Sans (licenza OFL, `ui/OFL.txt`).

## Prove

```
godot --headless --path . --import
godot --headless --path . --script res://test/prove.gd                 # regole
godot --headless --path . res://test/controlli.tscn       # salvataggi, audio, shader, dialoghi, finestre
godot --headless --path . --fixed-fps 30 res://test/giro.tscn          # partita intera, con tocchi sullo schermo
godot --headless --path . --fixed-fps 30 res://test/giro.tscn -- iride # la storia a parte
godot --headless --path . --fixed-fps 30 res://test/giro.tscn -- isola # solo la città del capitolo 2
```

## APK

`strumenti/apk.sh` crea `build/altra-riva.apk`. Servono i modelli di esportazione di Godot 4.8, JDK 17, l'SDK Android e la chiave di firma, che non sta nella repo. La chiave deve restare sempre la stessa: se cambia, Android rifiuta l'aggiornamento.
A ogni uscita aumentare `version/code` e `version/name` in `export_presets.cfg` e `config/version` in `project.godot`.
