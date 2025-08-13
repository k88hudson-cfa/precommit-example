
# Install all dependencies
install:
    uv lock --upgrade
    uv sync --all-extras --frozen

# Run the application
run: install
    uv run main.py

# Run unit tests
test *args: install
    uv run pytest {{ args }}

_check_commands:
    uv run ruff format --check
    uv run ruff check --fix

# Read-only check for formatting/lint rules
check: install
    @just _check_commands || { \
        printf 'Try running this command:\n\n\033[1mjust fix\n\033[0m\n'; \
        exit 1; \
    }

# Modify files to comply with formatting/lint rules
fix: install
    uv run ruff format
    uv run ruff check --fix

# Setup a compatible version of python via uv
setup-python:
    uv python install

# Setup python, git hooks, and dependencies
[group('setup')]
setup:
    # Check if uv is installed, install if not
    @which uv >/dev/null 2>&1 || { \
        error("uv not found. Please visit https://docs.astral.sh/uv/getting-started/installation/ to install uv")
    }
    @just setup-python
    @just install
    @just hook

# Install git hooks
[group('setup')]
hook: install
    uv run pre-commit install --install-hooks --overwrite

# Uninstall git hooks
[group('setup')]
unhook: install
    uv run pre-commit uninstall

# Called by pre-commit hook
[group('automation')]
pre-commit: install
    @just check


# Called by pre-push hook
[group('automation')]
pre-push: install
    @just check
    @just test




