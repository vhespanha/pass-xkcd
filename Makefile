PREFIX ?= /usr/local
MANDIR ?= $(PREFIX)/share/man
EXTENSION_DIR ?= ${PREFIX}/lib/password-store/extensions
DESTDIR ?=

all:
	@echo "pass-xkcd is a shell script, so there is nothing to do. Try \"make install\" instead."

install:
	@install -d "$(DESTDIR)$(MANDIR)/man1" && install -m 0644 pass-xkcd.1 "$(DESTDIR)$(MANDIR)/man1/pass-xkcd.1"
	@install -d "$(DESTDIR)$(EXTENSION_DIR)/" && install -m 0755 xkcd.bash "$(DESTDIR)$(EXTENSION_DIR)/xkcd.bash"

uninstall:
	@rm -vrf \
		"$(DESTDIR)$(EXTENSION_DIR)/xkcd.bash" \
		"$(DESTDIR)$(MANDIR)/man1/pass-xkcd.1"

.PHONY: install uninstall
