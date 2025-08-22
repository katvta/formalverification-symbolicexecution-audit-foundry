# MathMasters – Biblioteca Matemática Segura com Verificação Formal

## Visão Geral do Projeto

O MathMasters é uma biblioteca matemática de alta precisão projetada especificamente para aplicações críticas em contratos inteligentes Ethereum. Diferente de bibliotecas matemáticas tradicionais, este projeto incorpora **verificação formal completa** e **execução simbólica** como parte integrante do processo de desenvolvimento, garantindo que cada função matemática seja provada correta antes da implantação.

O projeto implementa operações matemáticas essenciais para DeFi, incluindo:
- Multiplicação e divisão seguras com arredondamento controlado
- Cálculos de porcentagem com precisão ajustável
- Operações com números de ponto fixo
- Funções exponenciais e logarítmicas otimizadas

A abordagem única deste projeto combina técnicas de:
- **Verificação Formal com Certora**: Provas matemáticas de correção
- **Execução Simbólica com Halmos**: Teste exaustivo com simbolização
- **Testes Unitários Tradicionais**: Validação de casos específicos

---

## Fluxo Operacional Detalhado

### Verificação Formal
1. O desenvolvedor escreve especificações formais para cada função
2. A ferramenta Certora verifica se o código implementa corretamente as especificações
3. Qualquer discrepância gera um counterexample detalhado
4. O desenvolvedor corrige o código até que todas as propriedades sejam verificadas

### Execução Simbólica
1. O Halmos simboliza entradas para funções matemáticas
2. Explora sistematicamente todas as possibilidades de caminhos de execução
3. Detecta automaticamente underflows, overflows e outros comportamentos indesejados
4. Gera counterexamples para falhas identificadas

### Testes Unitários Tradicionais
1. Testes específicos para casos de uso comuns
2. Testes de borda para valores extremos
3. Testes de comparação com implementações de referência
4. Testes de invariância para operações complexas

---

## Mecanismos de Segurança Implementados

### Verificação Formal Completa
- Todas as funções principais têm especificações formais verificadas com Certora
- Propriedades matemáticas fundamentais são formalmente provadas
- Garante que não há underflow/overflow em operações críticas
- Valida que arredondamentos seguem regras específicas

### Execução Simbólica Profunda
- Uso de Halmos para explorar caminhos de execução não óbvios
- Simbolização de entradas para testar todos os valores possíveis
- Detecção automática de casos extremos que causariam falhas
- Geração de counterexamples detalhados para depuração

### Precisão Controlada
- Funções com parâmetros de precisão configuráveis
- Estratégias de arredondamento explícitas (para cima, para baixo, ao mais próximo)
- Proteção contra perda de precisão em operações encadeadas
- Validação de resultados com margens de erro definidas

### Otimização Segura
- Balanceamento entre eficiência de gas e segurança
- Eliminação de operações redundantes sem comprometer a correção
- Uso de técnicas de baixo nível apenas quando comprovadamente seguras
- Documentação detalhada de suposições e limitações

---

## Detalhes Técnicos da Implementação

### Estrutura do Código
- **Biblioteca Stateless**: Todas as funções são `pure`, sem estado interno
- **Precisão Configurável**: Parâmetros de precisão definidos no momento da chamada
- **Arredondamento Controlado**: Opções explícitas para diferentes estratégias
- **Verificação de Intervalo**: Validação rigorosa de entradas antes de operações

### Funções Principais
- `mulDiv`: Multiplicação segura seguida de divisão com arredondamento controlado
- `fullMulDiv`: Multiplicação de 512 bits seguida de divisão
- `sqrt`: Cálculo de raiz quadrada com precisão ajustável
- `pow`: Função exponencial otimizada para bases e expoentes racionais
- `log2`: Logaritmo binário com precisão configurável

### Estratégias de Arredondamento
- `ROUND_DOWN`: Arredonda para o menor valor possível
- `ROUND_UP`: Arredonda para o maior valor possível
- `ROUND_HALF_UP`: Arredonda para o valor mais próximo, com metades para cima
- `ROUND_HALF_DOWN`: Arredonda para o valor mais próximo, com metades para baixo

---

# Configuração do Ambiente

## 1. Git

Necessário para clonar o repositório e gerenciar submódulos.

**Instalação (Linux - Debian/Ubuntu):**
```bash
sudo apt update && sudo apt install git -y
```

**Verificação:**
```bash
git --version
# Deve retornar algo como: git version 2.34.1
```

## 2. Foundry (Forge, Anvil, Cast)

Kit de desenvolvimento profissional para Solidity.

**Instalação:**
```bash
curl -L https://foundry.paradigm.xyz | bash
```

**Carregar no shell:**
```bash
source ~/.bashrc  # Para bash
# OU
source ~/.zshrc   # Para zsh
```

**Instalar Foundry:**
```bash
foundryup
```

**Verificação:**
```bash
forge --version
# Deve retornar algo como: forge 0.10.0 (a12bc3d 2023-09-15T12:30:45.123456Z)
```

## 3. Python 3.11+

Usado para análise de segurança com Halmos e Certora.

**Instalação (Debian/Ubuntu):**
```bash
sudo apt install python3.11 python3.11-venv python3.11-dev -y
```

**Verificação:**
```bash
python3.11 --version
# Deve retornar algo como: Python 3.11.4
```

## 4. Ferramentas de Verificação Formal

**Instalação do Halmos:**
```bash
pipx install halmos
```

**Instalação do Certora:**
```bash
# Requer registro prévio no site da Certora
pipx install certora-cli
```

**Verificação:**
```bash
halmos --version
certoraRun --version
```

---

# Inicialização do Projeto

```bash
git clone https://github.com/Cyfrin/2-math-master-audit
cd 2-math-master-audit
make
```

O comando `make` executa sequencialmente:
1. Remoção segura de submódulos existentes
2. Instalação de dependências (forge-std, Halmos)
3. Compilação do projeto
4. Execução de testes unitários
5. Análise estática com Slither
6. Execução simbólica com Halmos
7. Verificação formal com Certora

Este é o fluxo padrão recomendado para validação completa do projeto após o clone.

---

# Comandos Principais

## Testes Unitários
```bash
make test
```

Para testes específicos:
```bash
make test ARGS="--match-test testMulDiv"
```

## Execução Simbólica com Halmos
```bash
halmos --config halmos.config.json
```

Para funções específicas:
```bash
halmos --function testMulDiv
```

## Verificação Formal com Certora
```bash
certoraRun src/MathMasters.sol --rule all
```

Para regras específicas:
```bash
certoraRun src/MathMasters.sol --rule mulDivCorrectness
```

## Cobertura de código
```bash
forge coverage
forge coverage --report debug
```

## Formatação de código
```bash
make format
```

## Estrutura do projeto
```bash
make scope
```

Exporta a estrutura para um arquivo:
```bash
make scopefile
```

## Nó local (Anvil)
```bash
make anvil
```

Inicia um nó local com:
- 10 contas pré-carregadas
- Tempo de bloco de 1s
- 1000 ETH em cada conta

---

# Análise de Segurança Avançada

### Executar Halmos (Execução Simbólica)
```bash
make halmos
```

Realiza análise profunda com:
- Simbolização de entradas
- Exploração de caminhos de execução
- Geração automática de counterexamples
- Validação de propriedades matemáticas

### Executar Certora (Verificação Formal)
```bash
make certora
```

Verifica formalmente:
- Correção matemática das operações
- Ausência de underflow/overflow
- Comportamento correto de arredondamento
- Invariantes de precisão

### Executar Slither
```bash
make slither
```

Analisa o projeto com foco em:
- Vulnerabilidades clássicas
- Padrões inseguros
- Problemas de gas
- Compatibilidade com EVM

---

# Arquitetura Detalhada

## Contratos (`./src/`)

### Biblioteca Principal
- `MathMasters.sol`: Biblioteca matemática de alta precisão
  - Implementa operações seguras com arredondamento controlado
  - Inclui funções para multiplicação, divisão, raiz quadrada e exponenciação
  - Define estratégias de arredondamento explícitas
  - Garante ausência de underflow/overflow em operações críticas

**Versão do Solidity:** 0.8.20  
**Modo de Otimização:** Ativado (200 rodadas)

---

# Atores e Permissões

| Atores | Permissões | Responsabilidades |
|--------|------------|-------------------|
| **Desenvolvedor** | - Escrita de especificações formais<br>- Implementação de funções | - Definir propriedades matemáticas<br>- Garantir correção do código |
| **Verificador Formal** | - Execução de verificação com Certora<br>- Análise de resultados | - Validar especificações<br>- Interpretar counterexamples |
| **Analista de Segurança** | - Execução de Halmos<br>- Análise de caminhos de execução | - Identificar casos extremos<br>- Validar segurança matemática |

---

# Limitações Técnicas Conhecidas

### Precisão Limitada
- Operações com números extremamente grandes ou pequenos podem perder precisão
- **Mitigação**: Definir limites claros de entrada e saída para cada função

### Custo de Gas
- Algumas operações com alta precisão têm custo de gas elevado
- **Mitigação**: Oferecer versões otimizadas com precisão reduzida

### Complexidade de Verificação
- A verificação formal de funções complexas pode ser demorada
- **Mitigação**: Dividir funções complexas em componentes menores verificáveis

### Dependência de Ferramentas
- Requer instalação de ferramentas especializadas (Halmos, Certora)
- **Mitigação**: Documentar claramente os requisitos de ambiente

---

# Escopo Completo da Auditoria

| Categoria | Detalhes |
|-----------|----------|
| **Commit Hash** | c7643faa1a188a51b2167b68250816f90a9668c6 |
| **Rede Alvo** | Ethereum (mainnet e testnets) |
| **Contratos em Escopo** | <pre>src/<br>  └── MathMasters.sol</pre> |
| **Versão do Solidity** | 0.8.20 |
| **Modo de Otimização** | Ativado (200 rodadas) |
| **Testes Incluídos** | <pre>test/<br>  ├── Base_Test.t.sol<br>  └── MathMasters.t.sol</pre> |
| **Ferramentas de Verificação** | Halmos (execução simbólica), Certora (verificação formal) |

---

# Fluxo de Auditoria Recomendado

Para uma auditoria completa, siga esta sequência:

1. **Verificação Formal Inicial**
   ```bash
   make certora
   ```

2. **Execução Simbólica**
   ```bash
   make halmos
   ```

3. **Testes Unitários**
   ```bash
   make test
   ```

4. **Análise Estática**
   ```bash
   make slither
   ```

5. **Análise de Cobertura**
   ```bash
   forge coverage --report debug
   ```

6. **Verificação Manual de Casos Críticos**
   - Testar operações com valores extremos
   - Validar comportamento de arredondamento em casos limites
   - Verificar precisão em operações encadeadas

---

# Considerações para Auditores

### Pontos Críticos para Verificação
1. **Correção Matemática**: Verificar se as implementações correspondem às especificações formais.
2. **Arredondamento**: Confirmar que todas as estratégias de arredondamento funcionam conforme especificado.
3. **Underflow/Overflow**: Validar que não ocorrem em nenhum caminho de execução.
4. **Precisão**: Verificar perda de precisão em operações encadeadas.

### Testes Específicos Recomendados
- Testar operações com valores próximos aos limites de uint256
- Testar combinações específicas que causam perda de precisão
- Validar comportamento com zero e um (casos triviais)
- Testar operações encadeadas para verificar acúmulo de erro

### Relatório de Encontrados
Qualquer vulnerabilidade crítica deve ser documentada com:
1. Descrição clara do problema matemático
2. Counterexample gerado por Halmos ou Certora
3. Impacto potencial na precisão ou segurança
4. Sugestão de correção matemática
5. Código de teste que reproduz o problema

---