bwrap := bwrap --bind $(os) / --proc /proc --dev /dev --clearenv

# gtk junk
$(os)/usr/share/glib-2.0/schemas/gschemas.compiled: $(out)/.rpm
	$(bwrap) /bin/update-mime-database /usr/share/mime
	$(bwrap) /bin/glib-compile-schemas /usr/share/glib-2.0/schemas/

extract: $(os)/usr/share/glib-2.0/schemas/gschemas.compiled
