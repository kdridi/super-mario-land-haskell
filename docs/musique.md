# Musique et sons

## Morceaux

Un fichier MIDI par morceau, avec des pistes nommées `channel 1`, `channel 2`, `wave` et `noise`, une par canal du circuit sonore.

- **Notes** : de do 2 (36) à si 7 (107), une seule à la fois par piste. Sur `noise`, seulement 42, 46 et 38.
- **Durées** : une note doit durer une des valeurs de la table du morceau (`note_lengths` dans `songs.toml`), en tics de 1/64 s. `quarter` donne le nombre de tics d'une noire. Une durée absente arrête la construction avec la position. Les silences sont découpés automatiquement.
- **Instrument** : changement de programme, choisi parmi `[instruments]`. La vélocité, le volume et les effets MIDI sont ignorés.
- **Marqueurs** : `pattern N` commence un motif ; deux motifs égaux sont stockés une fois. `loop` indique où reprendre ; sans lui, le morceau s'arrête.

Certains textes placés dans les pistes reproduisent des choix du fichier d'origine que les notes ne montrent pas :

| Texte | Effet |
|---|---|
| `keep length` | le motif commence sans indiquer sa durée |
| `restate length` | la durée est redite alors qu'elle n'a pas changé |
| `rest` | coupe un silence à cet endroit |
| `no end`, `no stop` | le motif ou la liste n'a pas de marque de fin (oublis de l'original) |

Ils sont inutiles pour une musique nouvelle, et tout autre texte est ignoré. Un séquenceur qui les supprime donne un morceau valable, mais plus une ROM identique.

## Conversion

`super-mario-land/formats/Formats/Smf.hs` lit le fichier MIDI (notes, changements de programme, noms de piste, textes et marqueurs ; le reste est ignoré), `src/Assets/Music.hs` en fait les sections `Note Lengths` et `Songs`. Dans `songs.toml`, `layout.note_lengths` donne l'ordre des tables de durées dans la ROM et `layout.order` celui des en-têtes et des données de morceaux ; ce qui n'est pas cité suit, par ordre alphabétique.

## Pilote

`super-mario-land/src/Game/Audio/Sequencer.hs` lit les motifs, `super-mario-land/src/Game/Audio/Driver.hs` est appelé par le timer. Le jeu demande un son en écrivant un numéro dans `wSongRequest`, `wSfxRequest`, `wWaveSfxRequest` ou `wNoiseSfxRequest` ; les constantes `SONG_*`, `SFX_*` et `NOISE_*` sont dans `super-mario-land/src/Game/Include/Audio.hs`. Un bruitage prend le canal à la musique, qui continue en silence.

Les bruitages sont écrits à la main dans `super-mario-land/src/Game/Audio/SfxSquare.hs` et `SfxNoise.hs` : valeurs de départ des registres, puis une petite routine appelée à chaque tic. Ils n'ont pas de format d'édition séparé.
