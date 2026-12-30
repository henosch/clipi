# clipi

[English](README.md) | **Deutsch**

Kopiert Text aus dem Terminal in deine Zwischenablage, auch über SSH. Du rufst es auf dem Server auf und fügst auf deinem eigenen Rechner ein.

```sh
clipi Hallo Welt           # Text kopieren
clipi < notizen.txt        # Datei kopieren
git diff | clipi           # Ausgabe eines Befehls kopieren
```

clipi schickt den Text als OSC-52-Steuerzeichen an dein Terminal, und das Terminal legt ihn in die Zwischenablage. Der Server braucht dafür kein X11, keine Portweiterleitung und keine Root-Rechte.

## Beispiele über SSH

Du meldest dich an, rufst clipi dort auf und fügst auf deinem eigenen Rechner ein. `user@server` steht für deinen eigenen Zugang.

```sh
ssh user@server

clipi < /etc/os-release              # ganze Datei
hostname -I | clipi                  # IP-Adressen
df -h | clipi                        # Speicherplatz
crontab -l | clipi                   # deine Cronjobs
journalctl -n 50 --no-pager | clipi  # letzte 50 Log-Zeilen
grep -n alias ~/.bashrc | clipi      # nur passende Zeilen
sed -n '10,30p' ~/.bashrc | clipi    # nur Zeile 10 bis 30
php index.php 2>&1 | clipi           # Fehlermeldungen mitkopieren
df -h | tee /dev/tty | clipi         # Ausgabe sehen und kopieren
```

`clipi cat datei.txt` kopiert die Wörter „cat datei.txt“, nicht die Datei. Nimm dafür `clipi < datei.txt`.

Ohne Anmeldung läuft clipi auf deinem eigenen Rechner. Auf dem Mac geht dort auch `pbcopy`:

```sh
ssh user@server 'df -h' | clipi
ssh user@server 'crontab -l' | pbcopy
```

clipi kopiert nur vom Server zu dir. So schickst du die Zwischenablage deines Macs auf den Server (überschreibt `notiz.txt`):

```sh
pbpaste | ssh user@server 'cat > notiz.txt'
```

## Terminal

Dein Terminal muss OSC 52 unterstützen, zum Beispiel iTerm2, kitty, WezTerm, GNOME Terminal oder Konsole. Manche Terminals begrenzen die Textlänge oder verlangen, dass man die Funktion erst einschaltet.

In iTerm2 schaltest du **Settings → General → Selection → Applications in terminal may access clipboard** ein.

Ohne clipi testest du es so auf dem Server. Beim Einfügen sollte dann `Hallo` erscheinen:

```sh
printf '\033]52;c;%s\a' "$(printf 'Hallo' | base64 | tr -d '\n')"
```

## Installieren

**Fertiges Programm für Linux**, ohne Compiler und Root-Rechte. Nimm `x86_64` oder `arm64`:

```sh
mkdir -p ~/.local/bin
curl -fL -o ~/.local/bin/clipi https://github.com/henosch/clipi/releases/latest/download/clipi-linux-x86_64
chmod +x ~/.local/bin/clipi
```

**Aus dem Quelltext**, unter Linux oder macOS:

```sh
git clone https://github.com/henosch/clipi.git
cd clipi
./install.sh                  # nach ~/.local/bin
./install.sh --prefix ORDNER  # woandershin
```

Ohne C-Compiler installiert `install.sh` stattdessen das Shell-Skript `clipi.sh`. Es braucht `bash` und `base64` oder `openssl` und lässt Zeilenumbrüche am Textende weg.

## Bauen

```sh
./build.sh                 # ./clipi für diesen Rechner
./build.sh --test          # bauen und testen (braucht python3)
./build.sh x86_64 arm64    # statische Linux-Programme (braucht zig), auch armv7 und i686
```

## Gut zu wissen

- Bei leerer Eingabe bleibt die Zwischenablage unverändert, der Exit-Code ist 1.
- Version 1.0 hat Text aus Pipes ohne Meldung nach 4095 Byte abgeschnitten. Version 2.0 behebt das.

## Lizenz

[MIT](LICENSE)

## Tags

#zwischenablage #clipboard #osc52 #terminal #ssh #cli #c #shell #linux #macos #arm64 #raspberrypi #iterm2 #kitty #wezterm
