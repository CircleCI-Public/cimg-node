#!/usr/bin/env bash
# Do not edit by hand; please use build scripts/templates to make changes
set -eo pipefail

docker context create cimg
docker buildx create --use cimg
docker buildx build --platform=linux/amd64,linux/arm64 --file 26.14/Dockerfile -t cimg/node:26.14.0 -t cimg/node:26.14 --push .
docker buildx build --platform=linux/amd64 --file 26.14/browsers/Dockerfile -t cimg/node:26.14.0-browsers -t cimg/node:26.14-browsers --push .
docker buildx build --platform=linux/amd64,linux/arm64 --file 24.23/Dockerfile -t cimg/node:24.23.0 -t cimg/node:24.23 --push .
docker buildx build --platform=linux/amd64 --file 24.23/browsers/Dockerfile -t cimg/node:24.23.0-browsers -t cimg/node:24.23-browsers --push .
