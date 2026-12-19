FROM cm2network/steamcmd:root
RUN apt-get update && apt-get install -y --no-install-recommends \
    libcurl4 libstdc++6 ca-certificates gosu && rm -rf /var/lib/apt/lists/*
COPY scripts/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]