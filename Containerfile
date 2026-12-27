FROM docker.io/ubuntu:26.10@sha256:29ac5e68db830ab61b7d77c1ffdb78c73f0631de88a5d77bf4399868f64f38dd

WORKDIR /tmp

ARG VCS_VERSION=edge
ARG VCS_REVISION=unknown

ENV VCS_VERSION=${VCS_VERSION}
ENV VCS_REVISION=${VCS_REVISION}

# https://snyk.io/de/blog/how-and-when-to-use-docker-labels-oci-container-annotations/
LABEL org.opencontainers.image.title="linter"
LABEL org.opencontainers.image.description="A container image composed of common linters"
LABEL org.opencontainers.image.source="https://github.com/georglauterbach/linter"
LABEL org.opencontainers.image.revision="${VCS_REVISION}"
LABEL org.opencontainers.image.base.name="docker.io/ubuntu:26.10"
LABEL org.opencontainers.image.version="${VCS_VERSION}"

ENV VERSION_ACTIONLINT=1.7.12
ENV VERSION_EDITORCONFIG_CHECKER=4.0.2
ENV VERSION_HADOLINT=2.15.1
ENV VERSION_SHELLCHECK=0.12.0
ENV VERSION_YAMLLINT=1.38.0-1
ENV VERSION_ZIZMOR=1.33.1

# When updating a version, update the checksums for both architectures as well
#
# hadolint ignore=DL3008
RUN case "$(uname -m)" in \
        ( x86_64 ) \
            HADOLINT_ARCHITECTURE=x86_64 \
            && SHA256_ACTIONLINT=8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8 \
            && SHA256_EDITORCONFIG_CHECKER=44efaef3ed14c6ab52eb87481d78e5e5c204796dccf26e2f4598a61ba17f8003 \
            && SHA256_HADOLINT=c7187db94eeeeca956519a6af171adc31453941a1e777961f6e680f697c8c507 \
            && SHA256_SHELLCHECK=11b3672390576d2dc9d7172d52d51a90f917100b07e0f840a1a96bcc6bc9294e \
            && SHA256_ZIZMOR=3e6a301c7a820a2501915f5a9de8c0486da82bdec7965f068477538a98743d43 ;; \
        ( aarch64 ) \
            HADOLINT_ARCHITECTURE=arm64 \
            && SHA256_ACTIONLINT=325e971b6ba9bfa504672e29be93c24981eeb1c07576d730e9f7c8805afff0c6 \
            && SHA256_EDITORCONFIG_CHECKER=abad76da8c9950fdc2a314bcd66969172aa823e9c595fa7e3a389a91e34d025e \
            && SHA256_HADOLINT=f6198ef8090f404dbb771abfee086eb8c48ac177f30da7fd3510aca35b344b5d \
            && SHA256_SHELLCHECK=67c620344c90f87fe229844d537bc45499c9e6bb93efeb136d0ccf05b6f51aed \
            && SHA256_ZIZMOR=aa487c792a7cbbe86e4f8dccd3b66de33b3b51813c090aaa0842d7ea08a3fc35 ;; \
        ( * ) echo "unsupported architecture '$(uname -m)'" >&2 ; exit 1 ;; \
    esac \
    && download() { wget --quiet -O "${1}" "${3}" && echo "${2}  ${1}" | sha256sum --check --quiet ; } \
    && apt-get -qq update \
    && apt-get -qq -o=Dpkg::Use-Pty=0 install --no-install-recommends ca-certificates wget \
    && download actionlint.tar.gz "${SHA256_ACTIONLINT}" \
        "https://github.com/rhysd/actionlint/releases/download/v${VERSION_ACTIONLINT}/actionlint_${VERSION_ACTIONLINT}_linux_$(dpkg --print-architecture).tar.gz" \
    && tar xzf actionlint.tar.gz -C /usr/local/bin actionlint \
    && download editorconfig-checker.tar.gz "${SHA256_EDITORCONFIG_CHECKER}" \
        "https://github.com/editorconfig-checker/editorconfig-checker/releases/download/v${VERSION_EDITORCONFIG_CHECKER}/editorconfig-checker-linux-$(dpkg --print-architecture).tar.gz" \
    && tar xzf editorconfig-checker.tar.gz -C /usr/local/bin editorconfig-checker \
    && download /usr/local/bin/hadolint "${SHA256_HADOLINT}" \
        "https://github.com/hadolint/hadolint/releases/download/v${VERSION_HADOLINT}/hadolint-linux-${HADOLINT_ARCHITECTURE}" \
    && download shellcheck.tar.gz "${SHA256_SHELLCHECK}" \
        "https://github.com/koalaman/shellcheck/releases/download/v${VERSION_SHELLCHECK}/shellcheck-v${VERSION_SHELLCHECK}.linux.$(uname -m).tar.gz" \
    && tar xzf shellcheck.tar.gz --strip-components 1 -C /usr/local/bin "shellcheck-v${VERSION_SHELLCHECK}/shellcheck" \
    && apt-get -qq -o=Dpkg::Use-Pty=0 install --no-install-recommends yamllint=${VERSION_YAMLLINT} \
    && download zizmor.tar.gz "${SHA256_ZIZMOR}" \
        "https://github.com/zizmorcore/zizmor/releases/download/v${VERSION_ZIZMOR}/zizmor-$(uname -m)-unknown-linux-gnu.tar.gz" \
    && tar xzf zizmor.tar.gz -C /usr/local/bin zizmor \
    && rm ./*.tar.gz \
    && chmod +x /usr/local/bin/* \
    && apt-get -qq autoremove --purge ca-certificates wget \
    && rm -rf /var/cache/apt/archives /var/lib/apt/lists

COPY libbash       /etc/linters/libbash
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
COPY configuration /etc/linters/configuration

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
