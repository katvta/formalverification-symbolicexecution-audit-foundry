// SPDX-License-Identifier: AGPL-3.0-only
pragma solidity ^0.8.3;

import {Base_Test, console2} from "./Base_Test.t.sol";
import {MathMasters} from "src/MathMasters.sol";

/**
 * @title MathMastersTest
 * @notice Conjunto de testes unitários e fuzzing para a biblioteca MathMasters.
 * @dev
 * - Usa `Base_Test` como contrato base (herda funções auxiliares como `uniSqrt` e `solmateSqrt`).
 * - Verifica as implementações de multiplicação em ponto fixo (`mulWad`, `mulWadUp`)
 *   e da raiz quadrada inteira (`sqrt`).
 * - Testes seguem dois estilos:
 *   * **Determinísticos**: com valores fixos conhecidos.
 *   * **Fuzzing**: com entradas arbitrárias (`uint256`) para buscar inconsistências.
 */
contract MathMastersTest is Base_Test {
    /*//////////////////////////////////////////////////////////////
                             TESTES: mulWad
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Testa `mulWad` com casos fixos.
     * @dev
     * - `mulWad(x, y)` ≈ (x * y) / 1e18 (multiplicação em "wad", 18 casas decimais).
     * - Verifica corretude em exemplos simples e em números pequenos (onde resultado zera).
     */
    function testMulWad() public {
        assertEq(MathMasters.mulWad(2.5e18, 0.5e18), 1.25e18); // 2.5 * 0.5 = 1.25
        assertEq(MathMasters.mulWad(3e18, 1e18), 3e18);        // 3 * 1 = 3
        assertEq(MathMasters.mulWad(369, 271), 0);             // valor pequeno, divisão por 1e18 => 0
    }

    /**
     * @notice Teste fuzz de `mulWad` com entradas arbitrárias.
     * @dev
     * - Garante que não ocorre overflow antes de multiplicar.
     * - Caso seguro, compara `mulWad(x,y)` com `(x*y)/1e18`.
     * - Estratégia: usa `unchecked` e checagem `(x*y)/x == y` para detectar overflow.
     */
    function testMulWadFuzz(uint256 x, uint256 y) public pure {
        // Ignorar casos onde x * y gera overflow.
        unchecked {
            if (x != 0 && (x * y) / x != y) return;
        }
        assert(MathMasters.mulWad(x, y) == (x * y) / 1e18);
    }

    /*//////////////////////////////////////////////////////////////
                             TESTES: mulWadUp
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Testa `mulWadUp` com casos fixos.
     * @dev
     * - `mulWadUp(x,y)` arredonda para cima.
     * - Diferença em relação a `mulWad`: em valores pequenos, não zera se houver resíduo.
     */
    function testMulWadUp() public {
        assertEq(MathMasters.mulWadUp(2.5e18, 0.5e18), 1.25e18);
        assertEq(MathMasters.mulWadUp(3e18, 1e18), 3e18);
        assertEq(MathMasters.mulWadUp(369, 271), 1); // arredondado para cima
    }

    /**
     * @notice Teste fuzz de `mulWadUp` com entradas arbitrárias.
     * @dev
     * - Lida com risco de overflow: só multiplica se y <= max / x.
     * - Caso válido: compara `mulWadUp` com a fórmula arredondada:
     *   * Se x*y == 0 → resultado deve ser 0.
     *   * Caso contrário → resultado = ((x*y - 1) / 1e18) + 1 (equivalente a "ceil").
     */
    function testMulWadUpFuzz(uint256 x, uint256 y) public {
        // Pular casos onde x * y estouraria o limite do uint256.
        if (x == 0 || y == 0 || y <= type(uint256).max / x) {
            uint256 result = MathMasters.mulWadUp(x, y);
            uint256 expected = x * y == 0 ? 0 : (x * y - 1) / 1e18 + 1;
            assertEq(result, expected);
        }
        // Se overflow seria inevitável, o teste não faz a asserção.
        // Em outro contexto, poderíamos marcar isso como falha ou validar revert esperado.
    }

    /*//////////////////////////////////////////////////////////////
                             TESTES: sqrt
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Testa `sqrt` com casos fixos conhecidos.
     * @dev
     * - Inclui casos triviais (0,1), quadrados perfeitos e valores grandes.
     * - Último teste: sqrt(type(uint256).max) = valor máximo que cabe em uint128 (~3.4e38).
     */
    function testSqrt() public {
        assertEq(MathMasters.sqrt(0), 0);
        assertEq(MathMasters.sqrt(1), 1);
        assertEq(MathMasters.sqrt(2704), 52);                 // 52^2 = 2704
        assertEq(MathMasters.sqrt(110889), 333);              // 333^2 = 110889
        assertEq(MathMasters.sqrt(32239684), 5678);           // 5678^2 = 32239684
        assertEq(MathMasters.sqrt(type(uint256).max), 340282366920938463463374607431768211455);
    }

    /**
     * @notice Fuzz test comparando `MathMasters.sqrt` com a versão `uniSqrt`.
     * @dev
     * - Assegura que ambas implementações retornam o mesmo valor para qualquer entrada.
     */
    function testSqrtFuzzUni(uint256 x) public pure {
        assert(MathMasters.sqrt(x) == uniSqrt(x));
    }

    /**
     * @notice Fuzz test comparando `MathMasters.sqrt` com a versão `solmateSqrt`.
     * @dev
     * - Assegura consistência entre implementações otimizadas (assembly vs alto nível).
     */
    function testSqrtFuzzSolmate(uint256 x) public pure {
        assert(MathMasters.sqrt(x) == solmateSqrt(x));
    }
}
