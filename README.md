Requires dnf, bsdtar, and dbus-uuidgen to create the directory tree, &
bwrap to run the "container".

Download & unpack all dependecies for gtk4-demo program into
`_out/x86_64/container`:

    $ ./not-a-container s=examples/gtk4.txt

Then start a sandboxed bash, from which you can execute the sandboxed
gtk4-demo:

    $ ./not-a-container s=examples/gtk4.txt test

(This invokes a copy of bin-wrapper.sh that binds `$HOME` into the
"container".)

Create a zip archive containing a wrapper for gtk4-demo:

    $ ./not-a-container s=examples/gtk4.txt 1.zip

`s=` argument requires a "spec" (see examples/mpv.txt for a
description).

## &#x2672; Loicense

MIT
