# Copyright 2020-2026 NV Access Limited, Christopher Toth
# 
# This file is part of the NVDA Remote Access Relay Server.
# 
# NVDA Remote Access Relay Server is free software: you can redistribute it and/or modify it under the terms
# of the GNU Affero General Public License as published by the Free Software Foundation, either version 3 of
# the License, or (at your option) any later version.
# 
# NVDA Remote Access Relay Server is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY;
# without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU Affero
# General Public License for more details.
# 
# You should have received a copy of the GNU Affero General Public License along with NVDA Remote Access Relay
# Server. If not, see <https://www.gnu.org/licenses/>.

FROM ghcr.io/astral-sh/uv:0.14.0-python3.15-alpine

# We need to set this here even though it is default,
# because if watch is enabled, this part of the Dockerfile may be re-run as remoteUser
# which doesn't have the necessary permissions to update bind mounts.
USER root

# Increases performance, but slows down start-up time
ENV UV_COMPILE_BYTECODE=1
# Keeps Python from buffering stdout and stderr
# to avoid situations where the application crashes without emitting any logs due to buffering.
ENV PYTHONUNBUFFERED=1
# Copy from the cache instead of linking since it's a mounted volume
ENV UV_LINK_MODE=copy

# Create imagetag.txt with build info
ARG GITHUB_BRANCH
ARG GITHUB_SHA
ENV GITHUB_BRANCH=${GITHUB_BRANCH}
ENV GITHUB_SHA=${GITHUB_SHA}

WORKDIR /app

RUN echo "${GITHUB_BRANCH}-${GITHUB_SHA}" > /app/imagetag.txt

RUN apk add --no-cache build-base libffi-dev pkgconf

# Install dependencies
RUN --mount=type=cache,target=/root/.cache/uv \
    --mount=type=bind,source=uv.lock,target=uv.lock \
    --mount=type=bind,source=pyproject.toml,target=pyproject.toml \
    uv sync --locked --no-install-project --no-dev

# Copy the application files
COPY server.py pyproject.toml uv.lock /app/

# Make sure everything is synched
RUN --mount=type=cache,target=/root/.cache/uv \ 
    uv sync --locked

RUN addgroup -S remotegroup && adduser -S remoteuser -G remotegroup
USER remoteuser
EXPOSE 6837
# Run the server
CMD ["uv", "run", "server.py", "--network-interface", "0.0.0.0"]
