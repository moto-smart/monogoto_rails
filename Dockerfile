# ─── Build stage ────────────────────────────────────────────────────────────
FROM ruby:3.3 AS build

ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends \
    build-essential \
    libpq-dev \
    libvips-dev \
    curl \
    git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /rails

COPY Gemfile Gemfile.lock ./

RUN bundle config set --local without "development test" && \
    bundle install --jobs 4 --retry 3 && \
    rm -rf ~/.bundle/ "${BUNDLE_PATH}"/ruby/*/cache "${BUNDLE_PATH}"/ruby/*/bundler/gems/*/.git

COPY . .

# Precompile assets (runs tailwind:build automatically)
RUN SECRET_KEY_BASE_DUMMY=1 bundle exec rails assets:precompile

# ─── Production stage ────────────────────────────────────────────────────────
FROM ruby:3.3-slim AS production

ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends \
    libpq5 \
    libvips42 \
    curl \
    && rm -rf /var/lib/apt/lists/*

RUN groupadd --system --gid 1000 rails && \
    useradd rails --uid 1000 --gid 1000 --create-home --shell /bin/bash

WORKDIR /rails

COPY --from=build --chown=rails:rails /usr/local/bundle /usr/local/bundle
COPY --from=build --chown=rails:rails /rails /rails

USER rails

COPY --chown=rails:rails entrypoints/docker-entrypoint.prod.sh /usr/local/bin/docker-entrypoint
RUN chmod +x /usr/local/bin/docker-entrypoint

HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
    CMD curl -f http://localhost:3000/up || exit 1

ENTRYPOINT ["docker-entrypoint"]
EXPOSE 3000

# Thruster wraps Puma: adds HTTP/2, gzip/brotli, asset caching
CMD ["./bin/thrust", "./bin/rails", "server", "-b", "0.0.0.0"]
