ARCH := $(shell uname -m)
out := _out/$(ARCH)
os := $(out)/container
rpm := $(out)/rpm

$(out)/.rpm: $(out)/.rpm.download
	mkdir -p $(os)
	for i in $(rpm)/*.rpm; do \
	  echo Extracting `basename $$i`; \
	  bsdtar xfU $$i -C $(os) \
	    --exclude usr/share/doc --exclude usr/share/info \
	    --exclude usr/lib/.build-id --exclude usr/include \
	    --exclude usr/share/locale --exclude usr/share/man \
	  || exit 1; \
	done
	mv $(os)/lib64/* $(os)/usr/lib64/
	cd $(os) && rmdir lib64 && ln -s usr/lib64
	mkdir --p $(os)/$(HOME)
	echo "$(USER):x:$(UID):$(GID):TEST USER:$(HOME):/bin/bash" >> $(os)/etc/passwd
	$(bwrap) --clearenv /bin/glib-compile-schemas /usr/share/glib-2.0/schemas/
	touch $@

$(out)/.rpm.download: rpm.txt
	$(call rpm-download,$(rpm))

define rpm-download =
@mkdir -p $(1)
cat $< | xargs dnf --config=dnf/dnf.conf --setopt=reposdir=dnf --setopt=cachedir=$(out)/dnf-cache download --destdir=$(1) --arch $(ARCH) --arch noarch --resolve --alldeps
touch $@
endef

clean-os:
	sudo rm -rf $(os)
	rm -f $(out)/.rpm

bwrap := bwrap --bind $(os) / --proc /proc --dev /dev --bind $$XDG_RUNTIME_DIR $$XDG_RUNTIME_DIR --dev-bind /dev/dri /dev/dri --dev-bind /dev/snd /dev/snd --bind /sys /sys --bind-try /etc/X11/fontpath.d/ /etc/X11/fontpath.d/ --bind /usr/share/fontconfig /usr/share/fontconfig --bind /etc/fonts /etc/fonts --bind /usr/share/fonts /usr/share/fonts --bind $(HOME) $(HOME)

test: $(out)/.rpm
	$(bwrap) --chdir $(HOME) /bin/bash
