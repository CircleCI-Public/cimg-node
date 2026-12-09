#!/usr/bin/env bash
# Do not edit by hand; please use build scripts/templates to make changes
set -eo pipefail

docker context create cimg
docker buildx create --use cimg
docker buildx build --platform=linux/amd64,linux/arm64 --file 26.15/Dockerfile -t cimg/node:26.15.0 -t cimg/node:26.15 --push .
docker buildx build --platform=linux/amd64 --file 26.15/browsers/Dockerfile -t cimg/node:26.15.0-browsers -t cimg/node:26.15-browsers --push .
docker buildx build --platform=linux/amd64,linux/arm64 --file 24.24/Dockerfile -t cimg/node:24.24.0 -t cimg/node:24.24 --push .
docker buildx build --platform=linux/amd64 --file 24.24/browsers/Dockerfile -t cimg/node:24.24.0-browsers -t cimg/node:24.24-browsers --push .
docker buildx build --platform=linux/amd64,linux/arm64 --file 22.24/Dockerfile -t cimg/node:22.24.0 -t cimg/node:22.24 --push .
docker buildx build --platform=linux/amd64 --file 22.24/browsers/Dockerfile -t cimg/node:22.24.0-browsers -t cimg/node:22.24-browsers --push .
