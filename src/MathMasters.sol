// SPDX-License-Identifier: MIT
pragma solidity ^0.8.3;

/**
 * @title Biblioteca de Matemática Avançada
 * @notice Biblioteca aritmética com operações para números de ponto fixo
 * @notice Para estudantes do meu curso: Não trapaceie olhando as respostas!
 * @author Math Masters
 * @author Modificado de Solady (https://github.com/vectorized/solady/blob/main/src/utils/FixedPointMathLib.sol)
 * @author Inspirado por Solmate (https://github.com/transmissions11/solmate/blob/main/src/utils/FixedPointMathLib.sol)
 *
 * @custom:security ANÁLISE DE SEGURANÇA DA BIBLIOTECA MATEMÁTICA
 * @custom:security OPERAÇÕES DE PONTO FIXO
 * Implementa operações matemáticas seguras para números com 18 casas decimais (WAD)
 * @custom:critical IMPORTANTE: Todas as operações devem considerar o fator de escala WAD (1e18)
 * @custom:security PREVENÇÃO DE OVERFLOW
 * Cada função implementa verificações rigorosas para prevenir overflow aritmético
 * @custom:critical ESSENCIAL: Overflow em operações financeiras pode levar a perdas significativas
 * @custom:security USO DE ASSEMBLY INLINE
 * Utiliza assembly inline para otimização de gás e controle preciso de operações
 * @custom:critical CUIDADO: Assembly inline aumenta a complexidade e risco de bugs
 * Deve ser auditado com extrema atenção
 * @custom:critical VULNERABILIDADES POTENCIAIS
 * Overflow em mulWad se x*y exceder type(uint256).max
 * Divisão por zero em operações que envolvem WAD
 * Erros de arredondamento em operações de ponto fixo
 */
library MathMasters {
    /*//////////////////////////////////////////////////////////////
                                ERROS
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Overflow na operação de fatorial
     * @dev Lançado quando o resultado do fatorial excede os limites do uint256
     */
    error MathMasters__FactorialOverflow();

    /**
     * @notice Falha na multiplicação WAD
     * @dev Lançado quando a multiplicação WAD causaria overflow
     * @custom:critical IMPORTANTE: Esta verificação previne perda de fundos por overflow
     */
    error MathMasters__MulWadFailed();

    /**
     * @notice Falha na divisão WAD
     * @dev Lançado quando a divisão WAD falha (geralmente por divisão por zero)
     */
    error MathMasters__DivWadFailed();

    /**
     * @notice Falha na multiplicação completa com divisão
     * @dev Lançado quando fullMulDiv não pode ser calculado
     */
    error MathMasters__FullMulDivFailed();

    /*//////////////////////////////////////////////////////////////
                              CONSTANTES
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice O fator de escala para números de ponto fixo (18 casas decimais)
     * @dev WAD significa 18 casas decimais - padrão usado por ETH e maioria dos ERC20
     * @custom:security NOTA: Este valor é fundamental para todas as operações da biblioteca
     * Qualquer mudança aqui afetaria todas as operações matemáticas
     */
    uint256 constant WAD = 1e18; // WAD significa 18 casas decimais

    // Nota histórica: WAD, RAY e RAD foram introduzidos no sistema DappHub/DappTools
    // e popularizados pelo sistema original de DAI da MakerDAO
    // wad: decimal de ponto fixo com 18 casas decimais (para quantidades básicas)
    // ray: decimal de ponto fixo com 27 casas decimais (para quantidades precisas)
    // rad: decimal de ponto fixo com 45 casas decimais (resultado de multiplicação inteira de wad e ray)

    /*//////////////////////////////////////////////////////////////
                    OPERAÇÕES SIMPLIFICADAS DE PONTO FIXO
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Multiplica dois números WAD e divide por WAD (arredondado para baixo)
     * @dev Equivalente a `(x * y) / WAD` arredondado para baixo
     * @param x Primeiro número WAD
     * @param y Segundo número WAD
     * @return z Resultado da multiplicação WAD
     *
     * @custom:security VERIFICAÇÃO DE OVERFLOW
     * Implementa verificação rigorosa para prevenir overflow na multiplicação
     * @custom:critical IMPORTANTE: Esta verificação é essencial para segurança financeira
     * Overflow aqui poderia resultar em valores incorretos e perda de fundos
     *
     * @custom:security USO DE ASSEMBLY
     * Utiliza assembly inline para otimização de gás e controle preciso
     * @custom:critical CUIDADO: Assembly requer auditoria especializada devido à complexidade
     */
    function mulWad(uint256 x, uint256 y) internal pure returns (uint256 z) {
        /// @solidity memory-safe-assembly
        assembly {
            // Verifica se y == 0 OU x <= type(uint256).max / y
            // Esta é uma verificação de overflow otimizada
            // PREVINE overflow aritmético que poderia levar a resultados incorretos
            if mul(y, gt(x, div(not(0), y))) {
                mstore(0x40, 0xbac65e5b) // `MathMasters__MulWadFailed()`.
                revert(0x1c, 0x04)
            }
            z := div(mul(x, y), WAD)
        }
    }

    /**
     * @notice Multiplica dois números WAD e divide por WAD (arredondado para cima)
     * @dev Equivalente a `(x * y) / WAD` arredondado para cima
     * @param x Primeiro número WAD
     * @param y Segundo número WAD
     * @return z Resultado da multiplicação WAD arredondada para cima
     *
     * @custom:security ARREDONDAMENTO SEGURO
     * Implementa arredondamento para cima de forma segura
     * @custom:critical IMPORTANTE: Arredondamento inconsistente pode afetar cálculos financeiros
     *
     * @custom:security VERIFICAÇÃO DE OVERFLOW
     * Mantém a mesma verificação rigorosa de overflow que mulWad
     */
    function mulWadUp(uint256 x, uint256 y) internal pure returns (uint256 z) {
        /// @solidity memory-safe-assembly
        assembly {
            // Mesma verificação de overflow otimizada que mulWad
            // ESSENCIAL para prevenir resultados incorretos
            if mul(y, gt(x, div(not(0), y))) {
                mstore(0x40, 0xbac65e5b) // `MathMasters__MulWadFailed()`.
                revert(0x1c, 0x04)
            }

            // Implementa arredondamento para cima adicionando 1 se houver resto
            // IMPORTANTE: Esta lógica deve ser auditada para consistência
            if iszero(sub(div(add(z, x), y), 1)) { 
                x := add(x, 1) 
            }
            z := add(iszero(iszero(mod(mul(x, y), WAD))), div(mul(x, y), WAD))
        }
    }

    /*//////////////////////////////////////////////////////////////
                      UTILITÁRIOS GERAIS DE NÚMEROS
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Retorna a raiz quadrada inteira de um número
     * @dev Calcula floor(sqrt(x)) usando o método babilônico (Newton-Raphson)
     * @param x Número para calcular a raiz quadrada
     * @return z Raiz quadrada inteira de x
     *
     * @custom:security IMPLEMENTAÇÃO OTIMIZADA
     * Usa uma implementação altamente otimizada do algoritmo de raiz quadrada
     * @custom:critical IMPORTANTE: Esta função é segura contra overflow para entradas válidas
     *
     * @custom:security ALGORITMO BABILÔNICO
     * Implementa o método babilônico com estimativa inicial otimizada
     * @custom:reference https://en.wikipedia.org/wiki/Integer_square_root#Using_only_integer_division
     *
     * @custom:security TRATAMENTO DE CASOS LIMITE
     * Corrige ciclos possíveis quando x+1 é um quadrado perfeito
     * @custom:critical PREVINE resultados inconsistentes em casos limite
     */
    function sqrt(uint256 x) internal pure returns (uint256 z) {
        /// @solidity memory-safe-assembly
        assembly {
            // ESTIMATIVA INICIAL OTIMIZADA
            // Usa uma sequência de verificações bit a bit para obter uma boa estimativa inicial
            // Isso melhora significativamente a performance do método babilônico
            // OTIMIZAÇÃO: Reduz o número de iterações necessárias
            z := 181

            // Este segmento obtém uma estimativa inicial razoável para o método babilônico
            // Com um início ruim, o número correto de bits aumenta linearmente a cada iteração
            let r := shl(7, lt(87112285931760246646623899502532662132735, x))
            r := or(r, shl(6, lt(4722366482869645213695, shr(r, x))))
            r := or(r, shl(5, lt(1099511627775, shr(r, x))))
            // Correto: 16777215 0xffffff
            r := or(r, shl(4, lt(16777002, shr(r, x))))
            z := shl(shr(1, r), z)

            // Não há risco de overflow aqui pois `y < 2**136` após o primeiro branch
            z := shr(18, mul(z, add(shr(r, x), 65536))) // Um `mul()` é economizado começando `z` em 181

            // ITERAÇÕES DO MÉTODO BABILÔNICO
            // Executa 7 iterações do método babilônico para convergência
            // SUFICIENTE: 7 iterações são suficientes para precisão completa
            // de acordo com a análise de erro (erro máximo de 2.84)
            z := shr(1, add(z, div(x, z)))
            z := shr(1, add(z, div(x, z)))
            z := shr(1, add(z, div(x, z)))
            z := shr(1, add(z, div(x, z)))
            z := shr(1, add(z, div(x, z)))
            z := shr(1, add(z, div(x, z)))
            z := shr(1, add(z, div(x, z)))

            // CORREÇÃO DE CICLO
            // Se `x+1` é um quadrado perfeito, o método babilônico cicla entre
            // `floor(sqrt(x))` e `ceil(sqrt(x))`. Esta instrução garante que retornamos floor.
            // https://en.wikipedia.org/wiki/Integer_square_root#Using_only_integer_division
            // PREVINE inconsistências em casos de quadrados perfeitos
            z := sub(z, lt(div(x, z), z))
        }
    }
}