FROM debian:12-slim AS source

ARG DAS_TOOL_VERSION=1.1.7
ARG DAS_TOOL_COMMIT=bb0954f4f45a2340e9cb9b896d412e477c6c49fc
ARG DAS_TOOL_SOURCE_SHA256=3633b69242209ceee9cd523e3458adbe89da9c52ecd8724afef2e2099923c56c

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      ca-certificates \
      curl \
      gawk \
      unzip; \
    rm -rf /var/lib/apt/lists/*

COPY docker/make-smoke-fixtures.sh /usr/local/bin/make-das-tool-smoke-fixtures

RUN set -eux; \
    curl --retry 5 --retry-delay 2 --retry-all-errors -fsSL \
      "https://codeload.github.com/cmks/DAS_Tool/tar.gz/refs/tags/${DAS_TOOL_VERSION}" \
      -o "/tmp/DAS_Tool-${DAS_TOOL_VERSION}.tar.gz"; \
    echo "${DAS_TOOL_SOURCE_SHA256}  /tmp/DAS_Tool-${DAS_TOOL_VERSION}.tar.gz" \
      | sha256sum -c -; \
    mkdir -p /tmp/das-tool /tmp/das-tool/db; \
    tar -xzf "/tmp/DAS_Tool-${DAS_TOOL_VERSION}.tar.gz" \
      -C /tmp/das-tool --strip-components=1; \
    unzip -q /tmp/das-tool/db.zip -d /tmp/das-tool/db; \
    chmod 0755 /usr/local/bin/make-das-tool-smoke-fixtures; \
    /usr/local/bin/make-das-tool-smoke-fixtures \
      /tmp/das-tool /tmp/das-tool-smoke; \
    printf '%s\n' \
      "upstream=cmks/DAS_Tool" \
      "tag=${DAS_TOOL_VERSION}" \
      "commit=${DAS_TOOL_COMMIT}" \
      "source_sha256=${DAS_TOOL_SOURCE_SHA256}" \
      "source_url=https://codeload.github.com/cmks/DAS_Tool/tar.gz/refs/tags/${DAS_TOOL_VERSION}" \
      "bundled_database=db.zip from the pinned upstream source archive" \
      > /tmp/source.txt

FROM debian:12-slim

ARG DAS_TOOL_VERSION=1.1.7

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      bash \
      coreutils \
      diamond-aligner \
      findutils \
      gawk \
      grep \
      ncbi-blast+ \
      perl \
      prodigal \
      pullseq \
      r-base-core \
      r-cran-data.table \
      r-cran-docopt \
      r-cran-magrittr \
      ruby \
      sed \
      unzip; \
    rm -rf /var/lib/apt/lists/*; \
    install -d \
      /opt/das_tool/share/doc/das_tool \
      /opt/das_tool/share/licenses/das_tool \
      /opt/das_tool/share/provenance \
      /opt/das_tool/share/testdata/tiny

COPY --from=source /tmp/das-tool/DAS_Tool /opt/das_tool/DAS_Tool
COPY --from=source /tmp/das-tool/src /opt/das_tool/src
COPY --from=source /tmp/das-tool/db /opt/das_tool/db
COPY --from=source /tmp/das-tool/README.md /opt/das_tool/share/doc/das_tool/README.md
COPY --from=source /tmp/das-tool/license.txt /opt/das_tool/share/licenses/das_tool/license.txt
COPY --from=source /tmp/das-tool/legal.txt /opt/das_tool/share/licenses/das_tool/legal.txt
COPY --from=source /tmp/source.txt /opt/das_tool/share/provenance/source.txt
COPY --from=source /tmp/das-tool-smoke/ /opt/das_tool/share/testdata/tiny/
COPY docker/das-tool-smoke.sh /usr/local/bin/das-tool-smoke

RUN set -eux; \
    chmod 0755 \
      /opt/das_tool/DAS_Tool \
      /opt/das_tool/src/*.sh \
      /opt/das_tool/src/*.rb \
      /usr/local/bin/das-tool-smoke; \
    ln -s /opt/das_tool/DAS_Tool /usr/local/bin/DAS_Tool; \
    ln -s /opt/das_tool/src/Fasta_to_Contig2Bin.sh /usr/local/bin/Fasta_to_Contig2Bin.sh; \
    ln -s /opt/das_tool/src/Contigs2Bin_to_Fasta.sh /usr/local/bin/Contigs2Bin_to_Fasta.sh; \
    dpkg-query -W > /opt/das_tool/share/provenance/debian-packages.tsv; \
    Rscript --vanilla -e "pkgs <- c('data.table','docopt','magrittr'); versions <- vapply(pkgs, function(x) as.character(packageVersion(x)), character(1)); write.table(data.frame(package=pkgs, version=versions), '/opt/das_tool/share/provenance/r-packages.tsv', sep='\t', quote=FALSE, row.names=FALSE)"; \
    das-tool-smoke buildtime

WORKDIR /root

ENV TAFFISH_ENV=TAFFISH
ENV TAFFISH_NAME=das_tool
