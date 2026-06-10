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
	mkdir --p $(os)/home/bob
	cp .bashrc $(os)/home/bob/
	echo 'bob:x:1000:100:BOB TEST USER:/home/bob:/bin/bash' >> $(os)/etc/passwd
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

test: $(out)/.rpm
	cp ~/.Xauthority $(os)/home/bob/
	bwrap --bind $(os) / --proc /proc --dev /dev --clearenv --bind $$XDG_RUNTIME_DIR $$XDG_RUNTIME_DIR --dev-bind /dev/dri /dev/dri --dev-bind /dev/snd /dev/snd --ro-bind /sys/dev/char /sys/dev/char --ro-bind '/sys/devices/pci0000:00' '/sys/devices/pci0000:00' --bind ~/Videos /home/bob/Videos  /bin/bash
