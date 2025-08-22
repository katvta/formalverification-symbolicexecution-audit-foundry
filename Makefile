# ==============================================================================
# Fluxos Recomendados:
#   make all           - Pipeline completo de build e testes
#   make security      - Pipeline de auditoria formal e análise estática
# ==============================================================================

-include .env

# Configuração básica
SHELL := /bin/bash
.DEFAULT_GOAL := all

# Configuração do Anvil
ANVIL_MNEMONIC := 'test test test test test test test test test test test junk'
ANVIL_ACCOUNTS := 10
ANVIL_BALANCE := 1000
ANVIL_BLOCK_TIME := 1

# Lista de alvos principais
.PHONY: all clean remove install update build test snapshot format anvil deploy \
        fund help setup-security-tools slither aderyn halmos certora append-counterexamples \
        scope scopefile security

# ==============================================================================
# Alvo padrão: pipeline de desenvolvimento (build + testes)
# ==============================================================================
all: remove install build test
	@echo ""
	@echo "✅ Pipeline de desenvolvimento concluído com sucesso"
	@echo "   - Submódulos removidos e reinstalados"
	@echo "   - Projeto compilado"
	@echo "   - Testes unitários executados"
	@echo ""

# ==============================================================================
# Limpeza de artefatos de compilação
# ==============================================================================
clean:
	@echo "🧹 Limpando artefatos de compilação..."
	forge clean
	@echo "✅ Limpeza concluída"

# ==============================================================================
# Remove submódulos de forma segura
# ==============================================================================
remove:
	@echo "🧹 Removendo submódulos e diretórios de dependências..."
	-git submodule deinit -f .
	-git rm -rf lib
	-rm -rf lib .git/modules
	> .gitmodules
	git add .gitmodules
	@echo "✅ Submódulos removidos (sem commit automático)"

# ==============================================================================
# Instala dependências do projeto
# ==============================================================================
install:
	@echo "📦 Instalando dependências..."
	@forge install foundry-rs/forge-std || { echo "❌ Falha ao instalar forge-std"; exit 1; }
	@forge install a16z/halmos-cheatcodes || { echo "❌ Falha ao instalar halmos-cheatcodes"; exit 1; }
	@echo "✅ Dependências instaladas com sucesso"

# Atualiza dependências
update:
	@echo "🔄 Atualizando dependências..."
	forge update
	@echo "✅ Dependências atualizadas"

# ==============================================================================
# Compilação
# ==============================================================================
build:
	@echo "⚙️  Compilando o projeto..."
	forge build --optimize --optimizer-runs 200
	@echo "✅ Compilação concluída"

# ==============================================================================
# Testes unitários
# ==============================================================================
test:
	@echo "🧪 Executando testes unitários..."
	forge test --ffi --optimize --optimizer-runs 200 --gas-report
	@echo "✅ Testes unitários concluídos"

# ==============================================================================
# Snapshot de gas
# ==============================================================================
snapshot:
	@echo "📊 Gerando snapshot de gas..."
	forge snapshot
	@echo "✅ Snapshot concluído"

# ==============================================================================
# Formatação de código
# ==============================================================================
format:
	@echo "🎨 Formatando código..."
	forge fmt
	@echo "✅ Formatação concluída"

# ==============================================================================
# Nó local com Anvil
# ==============================================================================
anvil:
	@echo "🌐 Iniciando nó local com Anvil..."
	anvil \
		-m '$(ANVIL_MNEMONIC)' \
		--steps-tracing \
		--block-time $(ANVIL_BLOCK_TIME) \
		--accounts $(ANVIL_ACCOUNTS) \
		--balance $(ANVIL_BALANCE) \
		--port 8545
	@echo "✅ Anvil em execução. Pressione Ctrl+C para interromper."

# ==============================================================================
# Deploy e Funding
# ==============================================================================
deploy:
	@if [ -z "$(ARGS)" ]; then echo "❌ ARGS não definido. Ex.: make deploy ARGS='--network sepolia'"; exit 1; fi
	@echo "🚀 Executando deploy..."
	forge script script/DeployMathMasters.s.sol:DeployMathMasters \
		--rpc-url $$(forge config --get rpc_endpoints.ethereum.sepolia) \
		$(ARGS) --broadcast --verify --slow
	@echo "✅ Deploy concluído"

fund:
	@if [ -z "$(ADDRESS)" ] || [ -z "$(AMOUNT)" ]; then \
		echo "❌ ADDRESS e AMOUNT são obrigatórios. Ex.: make fund ADDRESS=0x... AMOUNT=1"; exit 1; \
	fi
	@echo "💸 Enviando ether para $(ADDRESS)..."
	cast send $(ADDRESS) --value $(AMOUNT) \
		--rpc-url $$(forge config --get rpc_endpoints.ethereum.sepolia) \
		$(ARGS)
	@echo "✅ Funding concluído"

# ==============================================================================
# Configuração de ambiente virtual para análise formal e estática
# ==============================================================================
setup-security-tools:
	@echo "🔧 Configurando ambiente virtual para ferramentas de segurança..."
	@mkdir -p $$HOME/security-tools/formal-verification
	@if [ ! -d "$$HOME/security-tools/formal-verification" ]; then \
		python3.11 -m venv $$HOME/security-tools/formal-verification 2>/dev/null || \
		python3 -m venv $$HOME/security-tools/formal-verification; \
	fi
	@echo "✅ Ambiente virtual criado"
	@. $$HOME/security-tools/formal-verification/bin/activate && \
	pip install --upgrade pip && \
	pip install slither-analyzer halmos git+https://github.com/pcaversaccio/aderyn.git
	@echo "✅ Ferramentas de segurança instaladas"
	@echo "💡 Para ativar: source $$HOME/security-tools/formal-verification/bin/activate"

# ==============================================================================
# Análise de segurança
# ==============================================================================
slither:
	@if [ ! -d "$$HOME/security-tools/formal-verification" ]; then \
		echo "❌ Execute 'make setup-security-tools' primeiro"; exit 1; \
	fi
	@echo "🔍 Executando Slither..."
	@. $$HOME/security-tools/formal-verification/bin/activate && slither . --config-file slither.config.json
	@echo "✅ Slither concluído"

aderyn:
	@if [ ! -d "$$HOME/security-tools/formal-verification" ]; then \
		echo "❌ Execute 'make setup-security-tools' primeiro"; exit 1; \
	fi
	@echo "🔍 Executando Aderyn..."
	@if [ -x "$$HOME/security-tools/formal-verification/bin/aderyn" ]; then \
		$$HOME/security-tools/formal-verification/bin/aderyn . --config aderyn.config.json; \
	else \
		echo "⚠️  Aderyn não instalado"; \
	fi
	@echo "✅ Aderyn concluído"

halmos:
	@if [ ! -d "$$HOME/security-tools/formal-verification" ]; then \
		echo "❌ Execute 'make setup-security-tools' primeiro"; exit 1; \
	fi
	@echo "🔍 Executando Halmos..."
	@. $$HOME/security-tools/formal-verification/bin/activate && halmos --config halmos.config.json
	@echo "✅ Halmos concluído"

certora:
	@if [ ! -d "$$HOME/security-tools/formal-verification" ]; then \
		echo "❌ Execute 'make setup-security-tools' primeiro"; exit 1; \
	fi
	@echo "🔍 Executando Certora..."
	@if command -v certoraRun &> /dev/null; then \
		certoraRun src/MathMasters.sol --rule all; \
	else \
		echo "⚠️ Certora não instalado. Instale via pipx"; \
	fi
	@echo "✅ Certora concluído"

# ==============================================================================
# Pipeline de auditoria formal e análise estática
# ==============================================================================
security: setup-security-tools halmos certora slither aderyn
	@echo ""
	@echo "✅ Pipeline de auditoria concluído"

# ==============================================================================
# Counterexamples
# ==============================================================================
append-counterexamples:
	@if [ -f halmos-report.txt ]; then \
		git add halmos-report.txt; \
		git commit -m "chore: add halmos counterexamples"; \
	else \
		echo "ℹ️ Nenhum counterexample encontrado"; \
	fi

# ==============================================================================
# Estrutura do projeto
# ==============================================================================
scope:
	@echo "📂 Estrutura do projeto (src/)"
	@tree src/ 2>/dev/null || echo "❌ Diretório src/ não encontrado"

scopefile:
	@echo "📄 Exportando estrutura do projeto para scope.txt..."
	@rm -f scope.txt
	@tree src/ | sed 's/└/\\/g; s/├/|/g; s/──/-/g; s/│/|/g' > scope.txt
	@echo "✅ Estrutura salva em scope.txt"
