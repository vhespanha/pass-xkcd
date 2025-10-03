# pass-xkcd
A pass extension to generate xkcd-style passphrases

## Description
The [password-store](https://www.passwordstore.org/) utility has a built-in
password generator which works perfectly fine, except for when you need a
memorable password.

Passphrases with random words have incredible entropy and instead are very easy
to remember, to put it in [xkcd](https://xkcd.com)'s words:

[![xkcd comic](https://imgs.xkcd.com/comics/password_strength.png)](https://xkcd.com/936/)

## Usage
```
pass xkcd 0.1.0 - A pass extension to generate xkcd-style passphrases

Usage:
    pass xkcd [-h|--help] [-v|--version] [-l|--length <n>] [-s|--separator <s>] [-q|--quiet] [-f|--force] pass-name

Options:
    -l, --length <n>        Number of words in the passphrase (1-10, default: 4).
    -s, --separator <s>     Separator string between words (default: " ").
    -f, --force             Don't prompt before overwriting an existing password.
    -q, --quiet             Don't ask for confirmation before inserting the phrase.
    -h, --help              Show this help message and exit.
    -v, --version           Show version information.

More information may be found in the pass-xkcd(1) man page.
```

## Examples
### Generate a 4-word passphrase with default settings:
```sh
$ pass xkcd email/gmail
The generated passphrase for email/gmail is:
uphill rounding coroa triplane
Are you sure you want to proceed with this passphrase? [y/N] y

[main <hash>] Add given password for email/gmail to store.
 1 file changed, 2 insertions(+)
 create mode 100644 email/gmail.gpg

```

### Generate an 8-word passphrase using dashes as separators:
```
$ pass xkcd -l 8 -s "-" work/vpn
The generated passphrase for work/vpn is:
ringable-outvenom-pinrail-hippurid-swego-unshell-billycan-repocket
Are you sure you want to proceed with this passphrase? [y/N] y

[main <hash>] Add given password for work/vpn to store.
 1 file changed, 3 insertions(+)
 create mode 100644 work/vpn.gpg
```

## Installation
```sh
# git clone git.sr.ht/~vhespanha/pass-xkcd && cd pass-xkcd
# make install
```

## Documentation
After installation, you can check the `pass-xkcd` manpage.

## Contributing
Patches are extremely welcome.
