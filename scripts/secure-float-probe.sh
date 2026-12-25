TERMUX_PKG_HOMEPAGE=https://github.com/ashokaashte/termux-generator
TERMUX_PKG_DESCRIPTION="Isolated Android compiler header probe"
TERMUX_PKG_LICENSE=MIT
TERMUX_PKG_MAINTAINER="@termux"
TERMUX_PKG_VERSION=1
TERMUX_PKG_DEPENDS="libc++,graphene,libgtk-4"
termux_step_get_source() { mkdir -p "$TERMUX_PKG_SRCDIR"; }
termux_step_make() {
    set -e
    local resource
    resource="$("$CXX" -print-resource-dir)"
    echo "SECURE FLOAT RESOURCE: $resource"
    find "$TERMUX_PREFIX/include" "$TERMUX_STANDALONE_TOOLCHAIN/sysroot/usr/include" "$resource/include" -name float.h -print
    printf '#include <float.h>\n#include <cfloat>\nstatic_assert(FLT_EPSILON == __FLT_EPSILON__);\nstatic_assert(DBL_MANT_DIG == __DBL_MANT_DIG__);\n' > float.cc
    printf '#include <gtk/gtk.h>\n#include <cfloat>\nstatic_assert(FLT_EPSILON == __FLT_EPSILON__);\nstatic_assert(DBL_MANT_DIG == __DBL_MANT_DIG__);\n' > gtk.cc
    "$CXX" $CPPFLAGS -E -H -dM float.cc > float.macros 2> float.trace || :
    cat float.trace
    grep -E '^#define (FLT_EPSILON|DBL_MANT_DIG|__FLT_EPSILON__|__DBL_MANT_DIG__) ' float.macros || :
    if "$CXX" $CPPFLAGS -std=c++17 -fsyntax-only float.cc; then echo BASELINE_PASS; else echo BASELINE_FAIL; fi
    "$CXX" $CPPFLAGS -include "$resource/include/float.h" -std=c++17 -fsyntax-only float.cc
    "$CXX" $CPPFLAGS $(pkg-config --cflags gtk4) -include "$resource/include/float.h" -std=c++17 -fsyntax-only gtk.cc
    echo SECURE_FLOAT_PREFLIGHT_PASS
}
termux_step_make_install() {
    mkdir -p "$TERMUX_PREFIX/share/secure-float-probe"
    echo passed > "$TERMUX_PREFIX/share/secure-float-probe/result"
}
termux_step_install_license() { :; }
