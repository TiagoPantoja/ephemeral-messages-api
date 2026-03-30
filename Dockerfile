FROM elixir:1.15-alpine AS builder

RUN apk add --no-cache build-base git

WORKDIR /app

RUN mix local.hex --force && \
    mix local.rebar --force

ENV MIX_ENV=prod

COPY mix.exs mix.lock ./
RUN mix deps.get --only $MIX_ENV
RUN mix deps.compile

COPY lib lib
COPY priv priv
COPY config config

RUN mix compile
RUN mix release

FROM alpine:3.18 AS runner

RUN apk add --no-cache libstdc++ ncurses-libs openssl bash

RUN adduser -D -h /app appuser
USER appuser
WORKDIR /app

COPY --from=builder --chown=appuser:appuser /app/_build/prod/rel/ephemeral_api ./

EXPOSE 4000

ENV PORT=4000
ENV MIX_ENV=prod

CMD ["bin/ephemeral_api", "start"]