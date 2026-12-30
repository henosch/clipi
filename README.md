# clipi

**English** | [Deutsch](README.de.md)

Copies text from the terminal to your clipboard, even over SSH. Run it on a server and paste on your own computer.

```sh
clipi Hello world          # copy text
clipi < notes.txt          # copy a file
git diff | clipi           # copy command output
```

clipi sends the text to your terminal as an OSC 52 escape sequence, and the terminal puts it on the clipboard. The server needs no X11, no port forwarding and no root access.

## Examples over SSH

Log in, run clipi there and paste on your own computer. `user@server` stands for your own login.

```sh
ssh user@server

clipi < /etc/os-release              # a whole file
hostname -I | clipi                  # IP addresses
df -h | clipi                        # disk usage
crontab -l | clipi                   # your cron jobs
journalctl -n 50 --no-pager | clipi  # last 50 log lines
grep -n alias ~/.bashrc | clipi      # matching lines only
sed -n '10,30p' ~/.bashrc | clipi    # lines 10 to 30 only
php index.php 2>&1 | clipi           # include error messages
df -h | tee /dev/tty | clipi         # show the output and copy it
```

`clipi cat file.txt` copies the words "cat file.txt", not the file. Use `clipi < file.txt` instead.

Without logging in, clipi runs on your own computer. On a Mac, `pbcopy` works there too:

```sh
ssh user@server 'df -h' | clipi
ssh user@server 'crontab -l' | pbcopy
```

clipi only copies from the server to you. To send your Mac's clipboard to the server (this overwrites `note.txt`):

```sh
pbpaste | ssh user@server 'cat > note.txt'
```

## Terminal

Your terminal has to support OSC 52, for example iTerm2, kitty, WezTerm, GNOME Terminal or Konsole. Some terminals limit the length of the text or need the feature enabled first.

In iTerm2, turn on **Settings → General → Selection → Applications in terminal may access clipboard**.

To test it without clipi, run this on the server. Pasting should then give you `Hello`:

```sh
printf '\033]52;c;%s\a' "$(printf 'Hello' | base64 | tr -d '\n')"
```

## Install

**Ready-made binary for Linux**, no compiler or root needed. Use `x86_64` or `arm64`:

```sh
mkdir -p ~/.local/bin
curl -fL -o ~/.local/bin/clipi https://github.com/henosch/clipi/releases/latest/download/clipi-linux-x86_64
chmod +x ~/.local/bin/clipi
```

**From source**, on Linux or macOS:

```sh
git clone https://github.com/henosch/clipi.git
cd clipi
./install.sh               # to ~/.local/bin
./install.sh --prefix DIR  # somewhere else
```

Without a C compiler, `install.sh` installs the shell script `clipi.sh` instead. It needs `bash` and `base64` or `openssl`, and it drops trailing newlines.

## Build

```sh
./build.sh                 # ./clipi for this machine
./build.sh --test          # build and test (needs python3)
./build.sh x86_64 arm64    # static Linux binaries (needs zig), also armv7 and i686
```

## Good to know

- Empty input leaves the clipboard unchanged and returns exit code 1.
- Version 1.0 silently cut piped input off after 4095 bytes. Version 2.0 fixes that.

## License

[MIT](LICENSE)

## Tags

#clipboard #osc52 #terminal #ssh #cli #c #shell #linux #macos #arm64 #raspberrypi #iterm2 #kitty #wezterm
