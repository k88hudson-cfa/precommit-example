default:
    @just --list

setup:
    # Check if uv is installed, install if not
    @which uv >/dev/null 2>&1 || { \
        echo "uv not found. Please visit https://docs.astral.sh/uv/getting-started/installation/ to install uv"; \
        exit 1; \
    }
    @just install
    @just hook

install:
    uv lock --upgrade
    uv sync --all-extras --frozen

run: install
    uv run main.py

test *args: install
    uv run pytest {{ args }}

_check_commands:
    uv run ruff format --check
    uv run ruff check --fix

check: install
    @just _check_commands || { \
        printf 'Try running this command:\n\n\033[1mjust fix\n\033[0m\n'; \
        exit 1; \
    }

fix: install
    uv run ruff format
    uv run ruff check --fix

# Called by pre-commit before every commit
pre-commit: install
    @just check

# Called by pre-commit before every push
pre-push: install
    @just check
    @just test

hook: install
    uv run pre-commit install --install-hooks --overwrite

unhook: install
    uv run pre-commit uninstall


