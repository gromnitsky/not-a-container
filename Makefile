ARCH := $(shell uname -m)
out := _out/$(ARCH)
os := $(out)/container
rpm := $(out)/rpm

extract: $(out)/.rpm
$(out)/.rpm: $(out)/.rpm.download
	mkdir -p $(os)
	for i in $(rpm)/*.rpm; do \
	  $(if $(V),echo Extracting `basename $$i`;) \
	  bsdtar xfU $$i -C $(os) \
	    --exclude usr/share/doc --exclude usr/share/info \
	    --exclude usr/lib/.build-id --exclude usr/include \
	    --exclude usr/share/locale --exclude usr/share/man \
	  || exit 1; \
	done
	find $(os) -type f \! -readable -print0 | xargs -0tr rm -f
	find $(os) -type d \! -writable -print0 | xargs -0tr chmod 755
	find $(os) -type f \! -writable -print0 | xargs -0tr chmod 644
# FIXME: remnants of bsdtar sloppy work
	mv $(os)/lib64/* $(os)/usr/lib64/
	cd $(os) && rmdir lib64 && ln -s usr/lib64
	touch $@

-include post-extract.mk

$(out)/.rpm.download: rpm.txt
	$(call rpm-download,$(rpm))

define rpm-download =
@mkdir -p $(1)
grep -v ^# $< | xargs dnf --config=dnf/dnf.conf --setopt=reposdir=dnf --setopt=cachedir=$(out)/dnf-cache download --destdir=$(1) --arch $(ARCH) --arch noarch --resolve --alldeps
touch $@
endef

clean-os:
	rm -rf $(os)
	rm -f $(out)/.rpm

test: test-bash
test-%: $(out)/.rpm cmd-%
	$(out)/$*

cmd-%: runner.sh
	cp $< $(out)/$*

$(out)/%.zip: runner.sh $(out)/.rpm
	cd $(out) && bsdtar cfa $(notdir $@) `find * -maxdepth 0 -type f -executable` $(notdir $(os))
