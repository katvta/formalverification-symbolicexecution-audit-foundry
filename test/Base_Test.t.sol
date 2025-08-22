// SPDX-License-Identifier: MIT
pragma solidity ^0.8.3;

import {Test, console2} from "forge-std/Test.sol";

/**
 * @title Base_Test
 * @notice Contrato base para testes com funções auxiliares de raiz quadrada.
 * @dev
 * - Mantém a lógica original intacta. Apenas tradução e comentários detalhados.
 * - Inclui duas implementações de sqrt(a) para inteiros sem sinal (floor(sqrt(a))):
 *   1) `uniSqrt`: abordagem clássica (inspirada no Uniswap) usando o método de Newton.
 *   2) `solmateSqrt`: implementação otimizada em assembly (Solmate/FixedPointMathLib).
 *
 * Considerações de segurança/precisão:
 * - Ambas retornam a parte inteira da raiz (arredondam para baixo).
 * - Em Solidity >= 0.8, operações aritméticas checam overflow/underflow por padrão.
 * - `solmateSqrt` usa assembly; cuidado ao portar/alterar, pois remover checagens
 *   pode introduzir comportamentos inesperados se a lógica for modificada.
 * - Para x == 0, ambas retornam 0 (via fluxo de execução específico).
 *
 * Contexto de testes:
 * - Útil para comparar corretude e performance entre implementações em cenários de teste.
 * - Não altera estado; funções `pure`/`public pure` apropriadas para testes de unidade.
 */
contract Base_Test is Test {
    /*//////////////////////////////////////////////////////////////
                            FUNÇÕES AUXILIARES
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Calcula floor(sqrt(y)) usando iterações de Newton, inspirado no Uniswap.
     * @dev
     * - Complexidade: O(log y) iterações até convergir.
     * - Casos borda:
     *    * y == 0  -> retorna 0 (nenhum caminho altera `z`, então `z` fica 0).
     *    * 1 <= y <= 3 -> retorna 1.
     * - Para y > 3: inicializa aproximação e refina enquanto `x < z`.
     * - Não há chamadas externas; não há risco de reentrância.
     * - Em ^0.8.x, divisão por zero é impossível aqui dado o fluxo (x começa como y/2+1 >= 2).
     * @param y Valor de entrada (uint256) para o qual a raiz inteira será calculada.
     * @return z floor(sqrt(y)).
     */
    // Baseado no Uniswap
    function uniSqrt(uint256 y) internal pure returns (uint256 z) {
        if (y > 3) {
            // Inicializa `z` com o próprio `y` e `x` com uma aproximação positiva.
            z = y;
            uint256 x = y / 2 + 1;

            // Método de Newton: refina a aproximação enquanto ela melhora.
            // Invariante: x e z permanecem > 0, evitando divisão por zero abaixo.
            while (x < z) {
                z = x;
                // Próxima iteração de Newton: x' = (x + y/x) / 2
                // Observação: divisão inteira (truncamento), converge para floor(sqrt(y)).
                x = (y / x + x) / 2;
            }
        } else if (y != 0) {
            // Para y em {1,2,3}, a raiz inteira é 1.
            z = 1;
        }
        // Para y == 0, z permanece 0 (valor padrão de retorno).
    }

    /**
     * @notice Calcula floor(sqrt(x)) usando aproximação em ponto fixo e refinamento Newton-Raphson.
     * @dev
     * - Implementação baseada no Solmate (FixedPointMathLib), em assembly para eficiência.
     * - Estratégia:
     *    1) Estima `z` através de "bit shifts" conforme a ordem de magnitude de `x`.
     *    2) Aplica múltiplas iterações de Newton: z = (z + x/z) >> 1.
     *    3) Ajuste final para garantir não exceder a raiz inteira correta.
     * - Segurança/robustez:
     *    * `z` é inicializado com um valor não nulo (181 << shifts), impedindo div por zero.
     *    * Para x == 0: as iterações são seguras (div(0, z) == 0) e o resultado final se ajusta para 0.
     * - Observação: mantém o comportamento de arredondar para baixo.
     * - Referência: https://github.com/transmissions11/solmate/blob/main/src/utils/FixedPointMathLib.sol
     * @param x Valor de entrada (uint256) para o qual a raiz inteira será calculada.
     * @return z floor(sqrt(x)).
     */
    // Baseado no Solmate
    // https://github.com/transmissions11/solmate/blob/main/src/utils/FixedPointMathLib.sol
    function solmateSqrt(uint256 x) public pure returns (uint256 z) {
        assembly {
            // Copiamos x para y para manipular sem perder o original.
            let y := x

            // Passo 1: estimativa inicial de z conforme a magnitude de y.
            // Começa com uma constante mágica (181) que será deslocada para calibrar a escala.
            z := 181

            // Se y >= 2^128, reduzimos y em 128 bits e ampliamos z em 2^64.
            // Isso normaliza a magnitude de y para melhorar a aproximação inicial.
            if iszero(lt(y, 0x10000000000000000000000000000000000)) {
                y := shr(128, y)
                z := shl(64, z)
            }
            // Se y >= 2^64, reduzimos y em 64 bits e ampliamos z em 2^32.
            if iszero(lt(y, 0x1000000000000000000)) {
                y := shr(64, y)
                z := shl(32, z)
            }
            // Se y >= 2^32, reduzimos y em 32 bits e ampliamos z em 2^16.
            if iszero(lt(y, 0x10000000000)) {
                y := shr(32, y)
                z := shl(16, z)
            }
            // Se y >= 2^16, reduzimos y em 16 bits e ampliamos z em 2^8.
            if iszero(lt(y, 0x1000000)) {
                y := shr(16, y)
                z := shl(8, z)
            }

            // Ajuste fino da estimativa com multiplicação e deslocamento:
            // z = (z * (y + 2^16)) >> 18
            // Este passo aproxima ainda mais z da raiz antes das iterações de Newton.
            z := shr(18, mul(z, add(y, 65536)))

            // Passo 2: múltiplas iterações de Newton-Raphson.
            // Cada linha realiza: z = (z + x / z) >> 1
            // Observação: z > 0 por construção, então div(x, z) é seguro.
            z := shr(1, add(z, div(x, z)))
            z := shr(1, add(z, div(x, z)))
            z := shr(1, add(z, div(x, z)))
            z := shr(1, add(z, div(x, z)))
            z := shr(1, add(z, div(x, z)))
            z := shr(1, add(z, div(x, z)))
            z := shr(1, add(z, div(x, z)))

            // Passo 3: correção final para garantir floor(sqrt(x)).
            // Se (x / z) < z, então z está 1 unidade acima; decrementa em 1.
            z := sub(z, lt(div(x, z), z))
        }
    }
}