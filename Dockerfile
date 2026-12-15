FROM andy5995/slackware:15.0

USER root

# why doesn't this get set automatically, like HOME does?
ENV USER=root

RUN echo y | slackpkg update

#Returns an error if there are no packages to upgrade
RUN /bin/bash -c 'set -e; \
    r=0; \
    echo y | slackpkg upgrade-all || r=$?; \
    if [ $r -ne 0 ] && [ $r -ne 20 ]; then \
      exit $r; \
    fi'

# series a
RUN echo y | slackpkg install \
      dcron \
      dbus \
      infozip

# series ap
RUN echo y | slackpkg install \
      groff \
      sqlite

# series d
RUN echo y | slackpkg install \
      autoconf \
      autoconf-archive \
      automake \
      binutils \
      bison \
      cmake \
      doxygen \
      flex \
      gcc-11 \
      g++ \
      gettext-tools \
      git \
      guile \
      intltool \
      kernel-headers \
      libtool \
      llvm \
      m4 \
      make \
      meson \
      ninja \
      opencl-headers \
      perl \
      pkg-config \
      python-pip \
      python-setuptools \
      python3 \
      ruby \
      rust \
      sassc \
      strace

# series l
RUN echo y | slackpkg install \
      Mako \
      boost \
      brotli \
      cfitsio \
      clucene \
      dotconf \
      eigen3 \
      elfutils \
      exiv2 \
      expat \
      farstream \
      fftw \
      gc \
      gcr \
      gegl \
      gexiv2 \
      giflib \
      glib \
      glib-networking \
      glib2 \
      glibc \
      glibc-i18n \
      glibc-profile \
      glibmm \
      gmime \
      gmm \
      gmp \
      gnu-efi \
      gobject-introspection \
      graphene \
      graphite2 \
      gsl \
      gvfs \
      harfbuzz \
      hyphen \
      icon-naming-utils \
      icu4c \
      id3lib \
      isl \
      iso-codes \
      jansson \
      kdsoap \
      libarchive \
      libasyncns \
      libatasmart \
      libcap \
      libcap-ng \
      libclc \
      libcue \
      libedit \
      libevent \
      libexif \
      libffi \
      libgnome-keyring \
      libgnt \
      libgsf \
      libgtop \
      libidl \
      libidn \
      libidn2 \
      libmcrypt \
      libmng \
      libmpc \
      libnih \
      libnl \
      libnl3 \
      libnsl \
      libnss_nis \
      libpcap \
      libplist \
      libproxy \
      libpsl \
      libsass \
      libseccomp \
      libsecret \
      libsigc++ \
      libsigc++3 \
      libsigsegv \
      libssh \
      libssh2 \
      libtasn1 \
      libtiff \
      libunistring \
      libunwind \
      liburing \
      libusb \
      libusb-compat \
      libusbmuxd \
      libuv \
      libwebp \
      libwnck3 \
      libwpd \
      libwpg \
      libxml2 \
      libxslt \
      libyaml \
      libzip \
      lz4 \
      mlt \
      mm \
      mpfr \
      ncurses \
      openexr \
      opus \
      opusfile \
      orc \
      pcre \
      pcre2 \
      polkit \
      popt \
      pycurl \
      pyparsing \
      python-Jinja2 \
      python-MarkupSafe \
      python-PyYAML \
      python-appdirs \
      python-certifi \
      python-cffi \
      python-chardet \
      python-charset-normalizer \
      python-distro \
      python-dnspython \
      python-doxypypy \
      python-doxyqml \
      python-future \
      python-idna \
      python-notify2 \
      python-packaging \
      python-pbr \
      python-pillow \
      python-ply \
      python-pycparser \
      python-pygments \
      python-random2 \
      python-requests \
      python-setuptools_scm \
      python-six \
      python-tomli \
      python-urllib3 \
      qrencode \
      quazip \
      readline \
      rpcsvc-proto \
      rttr \
      rubygem-asciidoctor \
      sbc \
      serf \
      sg3_utils \
      shared-mime-info \
      slang \
      slang1 \
      tdb \
      tevent \
      utf8proc \
      woff2 \
      xapian-core \
      xxHash \
      zlib \
      zstd

# series n
RUN echo y | slackpkg install \
      ca-certificates \
      c-ares \
      curl \
      cyrus-sasl \
      gnutls \
      gpgme \
      krb5 \
      libassuan \
      libgcrypt \
      libgpg-error \
      nettle \
      nghttp2 \
      p11-kit \
      rsync \
      stunnel

RUN update-ca-certificates --fresh

# Get and install sbopkg
ARG SBOPKG_VER=0.38.3
ARG SBOPKG_NAME=sbopkg-$SBOPKG_VER-noarch-1_wsr.tgz
COPY ./$SBOPKG_NAME.sha256sum .
RUN /bin/bash -c 'curl -LO https://github.com/sbopkg/sbopkg/releases/download/$SBOPKG_VER/$SBOPKG_NAME && \
  sha256sum -c $SBOPKG_NAME.sha256sum &&  \
  installpkg $SBOPKG_NAME &&  \
  rm $SBOPKG_NAME*'

# Newer cmake in /opt/cmake-opt; on PATH only in login shells (profile.d)
RUN /bin/bash -c 'sbopkg -r && \
  MAKEFLAGS=-j$(nproc) sbopkg -B -i cmake-opt -e stop && \
  /opt/cmake-opt/bin/cmake --version && \
  rm -rf /tmp/SBo /tmp/cmake-opt-*.tgz /var/cache/sbopkg/* /var/lib/sbopkg/SBo'

# Install slapt-get
RUN /bin/bash -c 'git init slapt-get && cd slapt-get && git remote add origin https://github.com/jaos/slapt-get && \
  git fetch --depth 1 origin 8b09181ae3922a33c62ab1fb4201c23a7f6e5b5c && git checkout FETCH_HEAD && \
  ./slapt-get.Slackbuild && \
  installpkg slapt*txz && \
  cd - && \
  rm -rf slapt-get'

# Tests
# This just tests to make sure some basic development tools are
# installed and their dependencies are satisfied.
# First configure matches curl's own CI on this image (gnutls; curl >= 8.22
# needs OpenSSL 3 and Slackware 15.0 has 1.1.1)
ARG CURL_MAJ=8
ARG CURL_MIN=24
ARG CURL_PATCH=0
ARG CURL_VER=${CURL_MAJ}.${CURL_MIN}.${CURL_PATCH}
RUN /bin/bash -c 'cd /tmp \
  && curl -LO https://github.com/curl/curl/releases/download/curl-${CURL_MAJ}_${CURL_MIN}_${CURL_PATCH}/curl-$CURL_VER.tar.xz \
  && tar xf curl*xz -C /tmp \
  && cd /tmp/curl-$CURL_VER \
  && autoreconf -if \
  && mkdir build && cd build \
  && ../configure --enable-debug --with-gnutls --with-libssh2 --with-gssapi --enable-ares --without-ca-bundle --with-ca-path=/etc/ssl/certs \
  && make -j$(nproc) \
  && make -C tests -j$(nproc) \
  && cd .. && rm -rf build && mkdir build && cd build \
  && ../configure --enable-warnings --enable-werror --with-gnutls \
  && make -j$(nproc) \
  && make -C tests -j$(nproc) \
  && cd \
  && rm -rf /tmp/curl*'

# Test a meson build
ARG RMW_VER=0.10.0
RUN /bin/bash -c 'cd /tmp \
  && curl -LO https://github.com/theimpossibleastronaut/rmw/releases/download/v$RMW_VER/rmw-$RMW_VER.tar.xz \
  && tar xf rmw-$RMW_VER.tar.xz \
  && cd rmw-$RMW_VER \
  && meson setup _build \
  && cd _build \
  && meson compile \
  && meson test \
  && cd / \
  && rm -rf /tmp/rmw* '

CMD ["/bin/bash","-l"]
