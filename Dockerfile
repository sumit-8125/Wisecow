FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive \
    PATH="/usr/games:${PATH}" \
    SRVPORT=4499

RUN apt-get update \
  && apt-get install -y --no-install-recommends bash fortune-mod fortunes-min cowsay netcat-openbsd ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --system --gid 10001 wisecow \
    && useradd --system --uid 10001 --gid 10001 --home-dir /app --no-create-home wisecow

WORKDIR /app
COPY --chown=10001:10001 wisecow.sh /app/wisecow.sh
RUN chmod 0555 /app/wisecow.sh

USER 10001:10001
EXPOSE 4499
ENTRYPOINT ["/app/wisecow.sh"]
