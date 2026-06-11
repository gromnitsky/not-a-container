# gtk junk
$(os)/usr/share/glib-2.0/schemas/gschemas.compiled: $(out)/.rpm
	bwrap --bind $(os) / --proc /proc --dev /dev --clearenv \
	 /bin/glib-compile-schemas /usr/share/glib-2.0/schemas/

extract: $(os)/usr/share/glib-2.0/schemas/gschemas.compiled
