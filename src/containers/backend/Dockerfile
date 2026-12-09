FROM rust:alpine

WORKDIR /app

RUN apk add --no-cache \
    grep \
    shadow \
    sed \
    su-exec \
    musl-dev \
    pkgconfig \
    openssl-dev \
    openssl-libs-static \
    netcat-openbsd

RUN cargo install cargo-watch && \
    cargo install sqlx-cli --version 0.9.1 --no-default-features --features native-tls,postgres

COPY ./saves ./saves
COPY entrypoint.sh ./entrypoint.sh
COPY healthcheckscript.sh ./healthcheckscript.sh

RUN chmod +x ./entrypoint.sh ./healthcheckscript.sh

ENTRYPOINT [ "./entrypoint.sh" ]
EXPOSE 3000
