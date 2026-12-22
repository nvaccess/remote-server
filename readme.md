# NVDA Remote Server Relay

This is a simple server used to relay connections for [NVDA Remote](https://nvdaremote.com)

## Basic Usage

This only works on Linux and WSL.

1. [Install uv](https://docs.astral.sh/uv/getting-started/installation/).
2. Obtain your TLS certificate, private key, and chain of trust and save them as `./cert`, `./privkey`, and `./chain`, respectively. Alternatively, specify their paths with `--certificate`, `--privkey`, and `--chain`.
3. Run the server with `uv run server.py`.

## Development

This project uses [pre-commit](https://pre-commit.com/) hooks to help ensure code quality.
These run automatically on pull requests, however it is still recommended to set them up locally.

```sh
uvx pre-commit install
```

## Docker

For development, generate a self-signed certificate in WSL using OpenSSL:

```sh
sh generate-certificates.sh localhost
```

Replace `localhost` with the hostname or IP address clients will use.
The script creates `cert`, `privkey`,
and `chain` in `.dev-certs` and refuses to overwrite existing files.
The certificate is valid for one week; clients must explicitly trust it.

The private key is readable by its Unix group so the non-root container can access it.
Use a WSL filesystem
that enforces Unix permissions, and ensure the key's group contains only trusted users
The development files are mounted read-only and excluded from the Docker build and Git.

For development, explicitly include the development Compose file and provide the private key's group ID:

```sh
TLS_GID="$(stat -c '%g' .dev-certs/privkey)" docker compose -f compose.yml -f compose.dev.yml up --build
```

The default deployment remains unchanged:

```sh
docker compose up
```

This will expose the server on port 6837, the default.

The project is pre-configured to support [Compose Watch](https://docs.docker.com/compose/how-tos/file-watch) to make developing in Docker easier.
To enable Watch, either press `w` when `docker compose up` has completed building and starting the container; or run `docker compose watch` to avoid mixing the application and Compose Watch logs.

* Changes will be synchronised and the server restarted whenever the code changes.
* Changes will be synchronised and the image rebuilt whenever dependencies change.
