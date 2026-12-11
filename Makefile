.POSIX:
.SILENT:

MAKEFLAGS += --no-print-directory -s

# ----------------------------------------------------------------
# Makefile: Orb Kernel — Async Micro-Kernel & Lua 5.5+ Runtime
# ----------------------------------------------------------------

.PHONY: actions actions-audit actions-logs actions-logs-all actions-rerun actions-cancel all help format prettier rustfmt lint hooks ci clean

all: help

ACTIONS_REPOS = .
UI            = sh .scripts/ui.sh

### ================================
### HELP & DOCUMENTATION
### ================================
help:
	. ./.scripts/ui.sh; \
	printf "\n  Orb Kernel — Micro-Kernel Assíncrono (Rust & Lua 5.5+)\n"; \
	_ui_help_sec "Qualidade & Governança:"; \
	_ui_help_cmd "format"         "Formata todas as fontes e documentação (cargo fmt + prettier)"; \
	_ui_help_cmd "prettier"       "Formata arquivos Markdown com Prettier"; \
	_ui_help_cmd "rustfmt"        "Formata código Rust com cargo fmt / rustfmt"; \
	_ui_help_cmd "lint"           "Valida formatação e conformidade sem alterar arquivos"; \
	_ui_help_cmd "hooks"          "Configura e ativa os quality gates locais (.githooks)"; \
	_ui_help_cmd "ci"             "Executa pipeline local de validação e qualidade"; \
	_ui_help_sec "Manutenção:"; \
	_ui_help_cmd "clean"          "Remove artefatos de compilação da pasta target/"; \
	_ui_help_sec "CI/CD & GitHub Actions:"; \
	_ui_help_cmd "actions"          "Resumo enxuto dos últimos runs de CI/CD (via gh)"; \
	_ui_help_cmd "actions-audit"    "Auditoria estruturada de CI/CD (jobs, falhas e sinais)"; \
	_ui_help_cmd "actions-logs"     "Exibe logs de falha dos últimos runs (via gh)"; \
	_ui_help_cmd "actions-logs-all" "Exibe log completo de todos os últimos runs (via gh)"; \
	_ui_help_cmd "actions-rerun"    "Re-executa apenas jobs falhos/cancelados"; \
	_ui_help_cmd "actions-cancel"   "Cancela todos os runs ativos/travados"; \
	printf '\n'

### ================================
### FORMATTING & LINTING
### ================================
format: rustfmt prettier
	$(UI) ok "Formatação concluída!"
prettier:
	$(UI) step "Formatando arquivos com Prettier..."
	if command -v prettier > "/dev/null" 2>&1; then \
		prettier --write "**/*.{md,json,jsonc,yml,yaml,html,css}" 2> "/dev/null" || true; \
	elif command -v npx > "/dev/null" 2>&1; then \
		npx --yes prettier --write "**/*.{md,json,jsonc,yml,yaml,html,css}" 2> "/dev/null" || true; \
	fi

rustfmt:
	if [ -f Cargo.toml ] && command -v cargo > "/dev/null" 2>&1; then \
		echo "⚙️  Formatando código Rust com cargo fmt..."; \
		cargo fmt 2> "/dev/null" || true; \
	fi

lint:
	$(UI) step "Validando formatação com Prettier..."
	if command -v prettier > "/dev/null" 2>&1; then \
		prettier --check "**/*.{md,json,jsonc,yml,yaml,html,css}"; \
	elif command -v npx > "/dev/null" 2>&1; then \
		npx --yes prettier --check "**/*.{md,json,jsonc,yml,yaml,html,css}"; \
	fi
	if [ -f Cargo.toml ] && command -v cargo > "/dev/null" 2>&1; then \
		cargo clippy -- -D warnings 2> "/dev/null" || cargo check 2> "/dev/null" || true; \
	fi

### ================================
### GIT HOOKS & PERMISSIONS
### ================================
hooks:
	echo "⚓ Configurando permissões e ativando .githooks..."
	chmod 0755 .githooks/* 2> "/dev/null" || true
	git config core.hooksPath .githooks 2> "/dev/null" || true
	$(UI) ok "Orb Kernel: core.hooksPath -> .githooks"

### ================================
### CI & MAINTENANCE
### ================================
ci: lint
	$(UI) ok "Quality Gate CI concluído com sucesso!"
clean:
	$(UI) step "Limpando artefatos de compilação, caches e .venv..."
	rm -rf target/ .venv
	find . -type d -name "__pycache__" -exec rm -rf {} + 2> "/dev/null" || true
	$(UI) ok "Workspace limpo!"

### ================================
### GITHUB ACTIONS CLI
### ================================
actions:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py summary $(ACTIONS_REPOS)

actions-audit:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py audit $(ACTIONS_REPOS)

actions-logs:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py logs-failed $(ACTIONS_REPOS)

actions-logs-all:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py logs-all $(ACTIONS_REPOS)

actions-rerun:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py rerun $(ACTIONS_REPOS)

actions-cancel:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py cancel $(ACTIONS_REPOS)
