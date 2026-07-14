# -----------------------------------------------------------
# Dockerfile for DiffRhyShiny
# Build once, then anyone can run the app with `docker run`.
# -----------------------------------------------------------

# 1) Base image: R + Shiny + tidyverse + common system libraries
FROM ghcr.io/rocker-org/shiny-verse:4.4.2

# 2) Extra system dependencies required by some R packages at compile time
RUN apt-get update && apt-get install -y --no-install-recommends \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
    libgit2-dev \
    cmake \
    libnlopt-dev \
    libnlopt0 \
    libgsl-dev \
    libgmp-dev \
    libmpfr-dev \
    libfontconfig1-dev \
    libharfbuzz-dev \
    libfribidi-dev \
    libfreetype6-dev \
    libpng-dev \
    libtiff5-dev \
    libjpeg-dev \
    libbz2-dev \
    libzstd-dev \
    liblzma-dev \
    libpcre2-dev \
    libicu-dev \
    && rm -rf /var/lib/apt/lists/*

# 3) Working directory for the Shiny app
WORKDIR /srv/shiny-server/app

# 4) Install R packages in a separate layer so code changes don't invalidate it
COPY install_packages.R /tmp/install_packages.R
RUN Rscript /tmp/install_packages.R

# 5) Copy the full application (app.R, methods/, data/, www/, On-Off_SwitchButton/, ...)
COPY . /srv/shiny-server/app/

# 6) Expose the Shiny port
EXPOSE 3838

# 7) Launch the app, listening on all interfaces
CMD ["R", "-e", "shiny::runApp('/srv/shiny-server/app', port = 3838, host = '0.0.0.0')"]
