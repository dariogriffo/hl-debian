FROM debian:bookworm

ARG hl_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG HL_RELEASE

RUN mkdir -p /output/usr/bin
RUN mkdir -p /output/usr/share/doc/hl
RUN mkdir -p /output/usr/share/man/man1
RUN mkdir -p /output/usr/share/bash-completion/completions
RUN mkdir -p /output/usr/share/fish/vendor_completions.d
RUN mkdir -p /output/usr/share/zsh/vendor-completions
RUN mkdir -p /output/DEBIAN

COPY ${HL_RELEASE}/hl /output/usr/bin/
COPY hl-extras/hl.1 /output/usr/share/man/man1/
COPY hl-extras/hl.bash /output/usr/share/bash-completion/completions/hl
COPY hl-extras/hl.fish /output/usr/share/fish/vendor_completions.d/
COPY hl-extras/_hl /output/usr/share/zsh/vendor-completions/
RUN gzip -9n /output/usr/share/man/man1/*.1
COPY output/DEBIAN/control /output/DEBIAN/
COPY output/DEBIAN/postinst /output/DEBIAN/postinst
COPY output/copyright /output/usr/share/doc/hl/
COPY output/changelog.Debian /output/usr/share/doc/hl/
COPY output/README.md /output/usr/share/doc/hl/

RUN sed -i "s/FULL_VERSION/$FULL_VERSION/" /output/usr/share/doc/hl/changelog.Debian
RUN sed -i "s/hl_VERSION/$hl_VERSION/" /output/DEBIAN/control
RUN sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control
RUN sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control

# A host umask of 002 leaks group-write bits through COPY (trap 35)
RUN chmod -R u=rwX,go=rX /output && chmod 755 /output/usr/bin/hl /output/DEBIAN/postinst

RUN dpkg-deb -Zxz --build /output /hl_${FULL_VERSION}.deb
