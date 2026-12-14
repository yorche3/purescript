# Efficient Sort — PureScript

Implementación de la especificación [08_Efficient_Sort](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort/) en **PureScript**, con **Spago 1.x** como gestor de paquetes y **test-unit** (`Test.Unit`) como framework de pruebas unitarias.

Cuatro algoritmos de ordenamiento: **quick sort** (tres grupos), **merge sort** (división a la mitad), **heap sort** (max-heap plano) y **red-black tree sort** (LLRB 2-3 con contador). Las secuencias son `Array Int` **inmutables**: las cuatro operaciones devuelven un valor nuevo y nunca tocan la entrada.

La ausencia del contrato se modela con un ADT propio, `SortSequence = Absent | Present (Array Int)`, de modo que `Absent` es distinguible de `Present []`, `Present [0]` y `Present [-1]` sin recurrir a `Maybe`/`Option` para el dominio.

---

## 📂 Archivos y estructura / Files & Structure

| Archivo | Propósito |
|---------|-----------|
| [`spago.yaml`](spago.yaml) | Configuración de **Spago 1.x**: dependencias, target de test y *package set*. |
| [`spago.lock`](spago.lock) | Resolución de dependencias generada por Spago (versionada). |
| [`src/EfficientSort.purs`](src/EfficientSort.purs) | Módulo `EfficientSort` — los 4 algoritmos, la superficie de prueba y los tipos del contrato (367 líneas). |
| [`test/Test/EfficientSortTests.purs`](test/Test/EfficientSortTests.purs) | Suite única con tres grupos: ordenamiento, heap y árbol (252 líneas). |
| [`test/Test/Main.purs`](test/Test/Main.purs) | Punto de entrada de las pruebas (`main :: Effect Unit`). |
| [`.gitignore`](.gitignore) | Ignora `output/`, `.spago/`, `node_modules/` y `bower_components/`. |
| [`.purs-repl`](.purs-repl) | Ajuste del REPL generado por `spago init`. |

**Estructura de directorios esperada:**

```text
efficient_sort/
├── spago.yaml                      # Configuración de Spago
├── spago.lock                      # Resolución de dependencias (versionada)
├── .gitignore                      # Ignora output/, .spago/ y node_modules/
├── src/
│   └── EfficientSort.purs          # 4 algoritmos + superficie de prueba + tipos
├── test/
│   ├── Main.purs                   # Punto de entrada de las pruebas
│   └── EfficientSortTests.purs     # 3 suites, 53 tests
├── output/                         # JavaScript generado (no versionado)
└── .spago/                         # Dependencias descargadas (no versionado)
```

---

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** Sigue el patrón de [`naive_sort`](../naive_sort/), [`numbers`](../../foundations/numbers/) y [`calculator`](../../foundations/unit_test/calculator/): módulo en `src/`, suites en `test/` y **test-unit**, con el layout que genera `spago init` (proyecto partido: `src/` y `test/Test/`). El módulo exporta solo el contrato y la superficie de prueba autorizada por la especificación; los ayudantes (`quickArray`, `mergeInto`, `siftLoop`, `rotateLeft`, `repair`, `emitInOrder`, …) quedan privados.

**EN:** Follows the pattern of [`naive_sort`](../naive_sort/), [`numbers`](../../foundations/numbers/) and [`calculator`](../../foundations/unit_test/calculator/): a module in `src/`, suites in `test/` and **test-unit**, using the layout produced by `spago init` (split project: `src/` and `test/Test/`). The module exports only the contract and the test surface authorised by the specification; the helpers (`quickArray`, `mergeInto`, `siftLoop`, `rotateLeft`, `repair`, `emitInOrder`, …) stay private.

**ES:** `spago init` solo declara `console`, `effect` y `prelude`. Con eso un `Array Int` es **intocable** (sin `length`, sin indexado y sin instancias: `Functor Array` vive en `arrays`), así que se añadieron a `package.dependencies` las dependencias mínimas **`arrays`**, **`st`** (para `Control.Monad.ST`) y **`maybe`** (`Prelude` no re-exporta `Maybe`). Todas resuelven desde el *package set* fijado sin red; `spago.lock` solo cambia su lista de dependencias.

**EN:** `spago init` only declares `console`, `effect` and `prelude`. With that an `Array Int` is **untouchable** (no `length`, no indexing, no instances: `Functor Array` lives in `arrays`), so the minimal dependencies **`arrays`**, **`st`** (for `Control.Monad.ST`) and **`maybe`** (`Prelude` does not re-export `Maybe`) were added to `package.dependencies`. All of them resolve offline from the pinned *package set*; `spago.lock` only changes its dependency list.

**Combinación aplicada:** un único fichero de pruebas con **3 suites** (`sorting and ownership`, `heap`, `red-black tree`) y **53 tests**: 44 del producto 4 algoritmos × 11 casos, 2 de heap y 7 de árbol.

**Applied combination:** a single test file with **3 suites** (`sorting and ownership`, `heap`, `red-black tree`) and **53 tests**: 44 from the 4 algorithms × 11 cases, 2 from the heap and 7 from the tree.

---

## 📄 Configuración clave / Key Configuration

### `spago.yaml`

```yaml
package:
  name: efficient-sort
  dependencies:
    - arrays
    - console
    - effect
    - maybe
    - prelude
    - st
  test:
    main: Test.Main
    dependencies:
      - arrays
      - foldable-traversable
      - maybe
      - test-unit
      - tuples
workspace:
  packageSet:
    registry: 82.0.1
  extraPackages: {}
```

**ES:** Paquete `efficient-sort`, *package set* de registro `82.0.1`, `test.main = Test.Main` y `test-unit` como dependencia de test. Herramientas verificadas: **Spago 1.0.4**, **purs 0.15.16**, **Node 22**.

**EN:** Package `efficient-sort`, registry *package set* `82.0.1`, `test.main = Test.Main` and `test-unit` as a test dependency. Verified tools: **Spago 1.0.4**, **purs 0.15.16**, **Node 22**.

---

## 🚀 Compilación y ejecución / Build & Run

**ES:** La compilación se ejecuta desde la carpeta del módulo (Spago toma `spago.yaml` del directorio actual):

**EN:** The build runs from the module folder (Spago takes `spago.yaml` from the current directory):

```text
$ spago build --offline
           Src   Lib   All
Warnings     0    15    15
Errors       0     0     0

✓ Build succeeded.
```

**ES:** La suite nativa:

**EN:** The native suite:

```text
$ spago test --offline
- Suite: sorting and ownership
  - Suite: quickSort
    ✓ Passed: unordered sequence
    ✓ Passed: sequence with duplicates
    ...
- Suite: heap
  ✓ Passed: heapBuild and successive extraction
  ✓ Passed: heap helpers on absent
- Suite: red-black tree
  ✓ Passed: empty tree
  ✓ Passed: invariants after each insertion of [1,2]
  ...
All 53 tests passed!

✓ Test succeeded for package "efficient-sort".
```

**ES:** Salida real del comando del catálogo del monorepo (`glot test purescript algorithms/efficient_sort`), que llama al runner nativo:

**EN:** Real output of the monorepo catalogue command (`glot test purescript algorithms/efficient_sort`), which calls the native runner:

```text
test: en verde / green
```

**ES:** La columna `Src` es **0** (las fuentes del paquete no producen avisos, y `--strict` promueve a error cualquier aviso propio). Los 15 avisos `Lib` son `UnusedDeclaration` **dentro de la dependencia `test-unit-17.0.0`**; no los produce este módulo ni son controlables desde él.

**EN:** The `Src` column is **0** (the package's own sources produce no warnings, and `--strict` promotes any project warning to an error). The 15 `Lib` warnings are `UnusedDeclaration` **inside the `test-unit-17.0.0` dependency**; they are not produced by this module nor controllable from it.

---

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Algoritmo / Algorithm | Estrategia / Strategy | Tiempo / Time | Memoria auxiliar / Auxiliary space | Entrada / Input | Fallo / Failure |
|---|---|---|---|---|---|
| `quickSort` | Tres grupos (menor, igual, mayor) con pivote central / Three groups (less, equal, greater) with middle pivot | $O(n \log n)$ promedio / $O(n^2)$ peor | $O(n)$ por nivel (partición/filtrado) / per level | `Array Int` inmutable / immutable | `Absent` |
| `mergeSort` | División a la mitad y fusión estable / Recursive halving and stable merge | $O(n \log n)$ en todos los casos / in all cases | $O(n)$ (buffer de fusión / merge buffer) | `Array Int` inmutable / immutable | `Absent` |
| `heapSort` | Max-heap plano sobre `STArray` local / Flat max-heap on a local `STArray` | $O(n \log n)$ peor / worst | $O(n)$ (copia `thaw` una vez) / one `thaw` copy | `Array Int` inmutable / immutable | `Absent` |
| `redBlackTreeSort` | LLRB 2-3 persistente con contador / Persistent counted LLRB | $O(n \log(d+1))$ construcción + $\Theta(n)$ emisión / build + emission | $O(n)$ árbol y salida / tree and output | `Array Int` inmutable / immutable | `Absent` |

### Quick Sort: separar antes de ordenar / Separate before sorting

**ES:** El pivote es el elemento central (`index arr (length arr / 2)`). Cada nivel separa el array en **menor**, **igual** y **mayor** con `filter` (tres pasadas lineales) y concatena `quickArray menor <> igual <> quickArray mayor`; el grupo igual **no** se ordena y conserva todas sus apariciones. Los intervalos de valores no se solapan, así que concatenar no reordena nada. Terminación: cada recursión recibe un grupo estrictamente más pequeño salvo el grupo igual, que no se recursa; todos iguales termina tras una sola partición. Ejemplo con `[4, 10, 3, 5, 1, 4]`, pivote `5`: menor `[4, 3, 1, 4]`, igual `[5]`, mayor `[10]`; cada grupo se ordena por separado y se concatenan.

**EN:** The pivot is the middle element (`index arr (length arr / 2)`). Each level splits the array into **less**, **equal** and **greater** with `filter` (three linear passes) and concatenates `quickArray less <> equal <> quickArray greater`; the equal group is **not** sorted and keeps all its occurrences. The value intervals do not overlap, so concatenation does not reorder anything. Termination: every recursive call gets a strictly smaller group except the equal group, which is never recursed; all-equal input ends after a single partition. Worked example with `[4, 10, 3, 5, 1, 4]`, pivot `5`: less `[4, 3, 1, 4]`, equal `[5]`, greater `[10]`; each group is sorted separately and concatenated.

### Merge Sort: ordenar antes de unir / Sort before joining

**ES:** Divide con `slice` a la mitad y fusiona en un `STArray` local con `new` + `push` (amortizado $O(1)$). La fusión toma la izquierda en igualdad, por lo que es **estable**. La base (`length <= 1`) devuelve el mismo valor sin copiar: en PureScript los arrays son inmutables, así que compartirlo no es observable.

**EN:** Splits with `slice` at the midpoint and merges into a local `STArray` with `new` + `push` (amortized $O(1)$). The merge takes the left side on ties, so it is **stable**. The base case (`length <= 1`) returns the same value without copying: in PureScript arrays are immutable, so sharing it is not observable.

### Heap Sort: conservar solo el orden necesario / Retain only the needed order

**ES:** `heapBuild` copia la entrada una vez con `STArray.thaw` y construye el max-heap de abajo arriba (`buildLoop`: `i` de `n/2 - 1` a `0`). La extracción intercambia `0` con `last` y llama a `siftLoop` sobre el prefijo `[0, last)`. `siftLoop` es **iterativo** (recursión de cola) y elige el hijo mayor con una comparación extra para decidir si baja por la izquierda o por la derecha. `siftDown` expone el mismo paso con validación de límites para que la prueba verifique el invariante tras cada extracción.

**EN:** `heapBuild` copies the input once with `STArray.thaw` and builds the max-heap bottom-up (`buildLoop`: `i` from `n/2 - 1` down to `0`). Extraction swaps `0` with `last` and calls `siftLoop` on the prefix `[0, last)`. `siftLoop` is **iterative** (tail recursion) and picks the largest child with an extra comparison to decide whether to descend left or right. `siftDown` exposes the same step with bounds validation so the test can check the invariant after every extraction.

### Red-Black Tree Sort: ordenar enlaces sin formar una cadena / Order links without forming a chain

**ES:** LLRB 2-3 **persistente** con el `RedBlackNode` del contrato (`Nil | RedBlackNode { key, count, color, left, right }`). Cada inserción reconstruye `O(log(d+1))` nodos y comparte los subárboles; las rotaciones reconstruyen dos nodos y **transfieren el color del enlace** (`color: n.color` en la nueva raíz, `Red` en el nodo descendido). `repair` aplica las tres reglas en orden: girar a la izquierda si hay enlace rojo a la derecha, girar a la derecha si hay dos rojos seguidos a la izquierda y cambiar colores si ambos hijos son rojos. `rbInsert` ennegrece la raíz. La emisión in-order empuja en un `STArray` con `push` amortizado `O(1)` y repite cada clave `count` veces: $\Theta(n)$.

**EN:** **Persistent** LLRB 2-3 using the contract's `RedBlackNode` (`Nil | RedBlackNode { key, count, color, left, right }`). Each insertion rebuilds `O(log(d+1))` nodes and shares subtrees; rotations rebuild two nodes and **transfer the link colour** (`color: n.color` on the new root, `Red` on the demoted node). `repair` applies the three rules in order: rotate left if there is a red right link, rotate right if there are two consecutive red left links, and flip colours if both children are red. `rbInsert` blackens the root. In-order emission pushes into an `STArray` with amortized `O(1)` `push` and repeats each key `count` times: $\Theta(n)$.

---

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Motivo / Reason |
|---|---|
| `SortSequence = Absent \| Present (Array Int)` | Hace `Absent` distinguible de `Present []`, `[0]` y `[-1]` sin gastar `Maybe` en el dominio; la especificación autoriza una representación etiquetada cuando el lenguaje no distingue ausencia de valor válido. |
| `RBTree` es un `newtype` sobre `RedBlackNode` | Mantiene la raíz opaca para la API de dominio; la prueba la lee con `rbRoot` (Vía B). |
| `heapSort`, `mergeSort` y la emisión usan `STArray` | Acceso y escritura `O(1)` sobre un buffer local acotado por `run`; evita degradar el heap a una lista indexada por recorrido. |
| `siftDown` valida límites y devuelve `Absent` | Cumple «invalid public calls return absent» sin mutar; la llamada válida devuelve la secuencia reparada. |
| `isRed` con `case` en lugar de `==` | `Color` es un tipo del contrato sin instancia `Eq`; derivarla cambiaría los tipos exportados. |
| `insertNode` repara también en clave repetida | El pseudocódigo aplica las tres reglas tras el `if/else` completo, con `count + 1` en la igualdad. |

---

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Aspecto / Aspect | Pseudocódigo / Pseudocode | PureScript |
|---|---|---|
| Ausencia / Absence | `absent` | `Absent` (ADT propio; no es la cadena `"absent"` ni `-1`) |
| Secuencia / Sequence | buffer mutable 0-based | `Array Int` inmutable, 0-based, con `index`/`slice`/`filter`; **toda** operación devuelve un valor nuevo |
| Propiedad / Ownership | quick/heap in-place; merge/árbol nuevo | las cuatro devuelven un valor nuevo; la identidad de contenedor no es observable |
| Quick | Hoare sobre buffer con pila $O(\log n)$ | tres grupos sobre el array (§3.3 de la guía para lenguajes funcionales); pila $O(\log n)$ por partición equilibrada |
| Merge | buffer de fusión `O(n)` | `STArray` local `new` + `push`; la base devuelve el mismo array (inmutable) |
| Heap | max-heap plano mutable | `STArray` local: `thaw` copia `O(n)` una vez, `peek`/`poke` en `O(1)` |
| Árbol / Tree | LLRB persistente u Okasaki | LLRB persistente: reconstrucción del camino, rotaciones con transferencia de color |
| Emisión / Emission | `append` amortizado `O(1)` | `STArray` con `push` amortizado `O(1)` dentro de `run` |
| Superficie de prueba | helpers `heap_build`/`sift_down`/`rb_*` | `heapBuild`, `siftDown`, `rbEmpty`, `rbInsert`, `rbToSequence`, `rbRoot` exportados en el módulo; `RedBlackNode` y `Color` públicos para inspección |
| Ubicación / Location | `src/efficient_sort.ext` | `src/EfficientSort.purs` + `test/Test/EfficientSortTests.purs` (layout de Spago) |
| Dependencias / Dependencies | ninguna | `arrays`, `st`, `maybe` añadidas a `package.dependencies` (sin ellas `Array Int` no se puede ni medir) |

---

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `quickSort` | Entrada ausente / Absent input | `Absent` | `quickSort Absent` → `Absent` |
| `mergeSort` | Entrada ausente / Absent input | `Absent` | `mergeSort Absent` → `Absent` |
| `heapSort` | Entrada ausente / Absent input | `Absent` | `heapSort Absent` → `Absent` |
| `redBlackTreeSort` | Entrada ausente / Absent input | `Absent` | `redBlackTreeSort Absent` → `Absent` |
| `heapBuild` (superficie de prueba / test surface) | Entrada ausente / Absent input | `Absent` | `heapBuild Absent` → `Absent` |
| `siftDown` (superficie de prueba / test surface) | Límites inválidos: `n <= 0`, `n > length`, `root < 0` o `root >= n` / Invalid bounds | `Absent`, sin tocar la secuencia / without touching the sequence | `siftDown (Present [4,2,1,3]) 0 0` → `Absent` |
| Caso ausente general / General absent case | `Absent` frente a `Present []`, `Present [0]` y `Present [-1]` | `Absent` | `quickSort (Present [])` → `Present []` |

**ES:** No hay códigos numéricos ni booleanos de éxito: las operaciones devuelven la secuencia ordenada o `Absent`. Una entrada vacía devuelve `Present []`, no `Absent`. No se lanzan excepciones para validar las entradas.

**EN:** There are no numeric or boolean success codes: the operations return the sorted sequence or `Absent`. Empty input returns `Present []`, not `Absent`. No exceptions are thrown to validate input.

---

## ✅ Cobertura de pruebas / Test coverage

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|---|:--:|---|
| Secuencia desordenada / Unordered sequence | Sí / Yes | `EfficientSortTests.purs:122` | Ejecutor `sortingSuite`: los cuatro algoritmos sobre `sortCases`; comprueba orden, longitud y frecuencias / all four algorithms over `sortCases`; checks order, length and frequencies |
| Secuencia con duplicados / Sequence with duplicates | Sí / Yes | `EfficientSortTests.purs:122` | Mismo ejecutor; las frecuencias confirman que no se pierde ninguna repetición / frequencies confirm no occurrence is lost |
| Todos iguales / All equal | Sí / Yes | `EfficientSortTests.purs:122` | El grupo igual del quick termina en una partición; el contador del árbol conserva la multiplicidad / quick's equal group ends after one partition; the tree counter keeps the multiplicity |
| Ascendente / Ascending | Sí / Yes | `EfficientSortTests.purs:122` | Entrada ya ordenada / already sorted input |
| Secuencia ordenada inversamente / Reverse-ordered sequence | Sí / Yes | `EfficientSortTests.purs:122` | Entrada descendente / descending input |
| Secuencia de tamaño impar y par / Odd and even sized sequences | Sí / Yes | `EfficientSortTests.purs:122` | `[3, 1, 2]` y `[4, 2, 1, 3]`; también aparecen en `heapBuild` y en las extracciones / also used by `heapBuild` and extraction |
| Secuencia con negativos / Sequence with negatives | Sí / Yes | `EfficientSortTests.purs:122` | `[0, -5, 7, -2, 3]`; el orden usual de enteros cubre negativos y cero / ordinary integer order covers negatives and zero |
| Dos elementos / Two elements | Sí / Yes | `EfficientSortTests.purs:122` | `[2, 1]`, `[1, 2]` y `[1, 1]` / three two-element inputs |
| Negativos repetidos / Repeated negatives | Sí / Yes | `EfficientSortTests.purs:122` | `[-1, 0, -1]`; distingue `-1` válido de ausencia / distinguishes valid `-1` from absence |
| Un solo elemento y vacía / Single element and empty | Sí / Yes | `EfficientSortTests.purs:122` | `[1]` y `[]` / single element and empty |
| Entrada ausente / Absent input | Sí / Yes | `EfficientSortTests.purs:138` | `absent input`, ejecutado para los cuatro algoritmos: `Absent`, `Present []`, `Present [0]` y `Present [-1]` / run for all four algorithms |
| Heap: `heapBuild` deja un max-heap / `heapBuild` leaves a max-heap | Sí / Yes | `EfficientSortTests.purs:150` | `isMaxHeap n built` más multiset y longitud sobre 10 entradas / plus multiset and length over 10 inputs |
| Heap: extracciones con sufijo ordenado / Extractions keep a sorted suffix | Sí / Yes | `EfficientSortTests.purs:150` | Tras cada `siftDown`: prefijo max-heap, sufijo ordenado y prefijo `<=` sufijo / after each `siftDown` |
| Árbol: invariantes tras cada inserción / Tree invariants after each insertion | Sí / Yes | `EfficientSortTests.purs:234` | Orden ABB con límites de ancestros, contadores positivos, sin rojo-rojo, sin enlace rojo a la derecha, igual altura negra, raíz negra y suma de contadores = inserciones / with ancestor bounds, positive counts, no red-red, no right-leaning red link, equal black height, black root and count sum = insertions |
| Árbol vacío / Empty tree | Sí / Yes | `EfficientSortTests.purs:230` | `rbEmpty` no tiene nodos y emite `[]` / `rbEmpty` has no nodes and emits `[]` |

**ES:** La suite tiene **53 tests** en un solo archivo: 44 del producto 4 algoritmos × (10 casos + ausencia), 2 de heap (`heapBuild` y `heap helpers on absent`) y 7 de árbol (`empty tree` más 6 secuencias de inserción). Las invariantes se leen con los helpers exportados (`heapBuild`, `siftDown`, `rbRoot`), nunca con un booleano opaco dentro de `src/`.

**EN:** The suite has **53 tests** in a single file: 44 from the 4 algorithms × (10 cases + absence), 2 from the heap (`heapBuild` and `heap helpers on absent`) and 7 from the tree (`empty tree` plus 6 insertion sequences). Invariants are read through the exported helpers (`heapBuild`, `siftDown`, `rbRoot`), never through an opaque boolean inside `src/`.

---

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| `Array Int` es inmutable: `heapBuild` y `siftDown` copian con `thaw` ($O(n)$) | El coste de cada extracción aislada incluye la copia; `heapSort` copia **una vez** y extrae sobre el buffer | Declarado en costes; es el precio de la inmutabilidad y el backend elegido para el heap es plano (`O(1)` por acceso) |
| `quickSort` filtra tres veces por nivel | Constante mayor que Hoare in-place; sigue siendo lineal por nivel | Es el esquema de tres grupos recomendado para lenguajes funcionales; alternativas in-place exigirían `STArray` y perder la pureza del algoritmo |
| La recursión corre sobre Node/JS | Entradas enormes pueden agotar la pila en las recursiones no tail (tres grupos, `insertNode`) | La profundidad esperada es $O(\log n)$ con particiones equilibradas; la suite usa entradas pequeñas |
| La dependencia `test-unit-17.0.0` emite 15 avisos `UnusedDeclaration` | El resumen de purs muestra `Warnings 0 15 15`; `Src` es 0 | No es controlable desde el módulo; el runner del catálogo exige cero avisos en las fuentes del paquete (`Src`) |

---

## 📝 Notas de implementación / Implementation Notes

- **ES:** Sin bucles: los recorridos son recursivos. `mergeInto`, `siftLoop`, `buildLoop`, `extractLoop` y `pushCount` son de **cola** (TCO en JS); `quickArray` y `insertNode` no lo son, con profundidad $O(\log n)$ esperada.
- **EN:** No loops: traversal is recursive. `mergeInto`, `siftLoop`, `buildLoop`, `extractLoop` and `pushCount` are **tail-recursive** (TCO in JS); `quickArray` and `insertNode` are not, with expected $O(\log n)$ depth.

- **ES:** `STArray` se crea y consume dentro de `ArrayST.run :: (forall h. ST h (STArray h a)) -> Array a`, así que la mutación no escapa del módulo. `peek` y `poke` reciben el **índice primero** (`peek i st`, `poke i v st`).
- **EN:** `STArray` is created and consumed inside `ArrayST.run :: (forall h. ST h (STArray h a)) -> Array a`, so mutation does not escape the module. `peek` and `poke` take the **index first** (`peek i st`, `poke i v st`).

- **ES:** `--strict` de Spago promueve a error los avisos **del proyecto**; los de dependencias siguen siendo avisos. Las fuentes de este módulo no emiten ninguno (`Warnings Src 0`).
- **EN:** Spago's `--strict` promotes **project** warnings to errors; dependency warnings stay warnings. This module's sources emit none (`Warnings Src 0`).

- **ES:** `rbToSequence` emite en orden in-order empujando `count` veces cada clave; `rbRoot` devuelve el nodo raíz para que la prueba recorra la estructura.
- **EN:** `rbToSequence` emits in in-order, pushing each key `count` times; `rbRoot` returns the root node so the test can walk the structure.

- **ES:** Este proyecto también está implementado en otros lenguajes. Explora el repositorio principal para consultar las demás versiones.
- **EN:** This project is also implemented in other languages. Explore the main repository to see the other versions.

---

## 🔍 Checklist de validación / Validation checklist

- [x] **ES:** La suite nativa se ejecutó y su salida real está copiada en este README. / **EN:** The native suite ran and its real output is copied in this README.
- [x] **ES:** _Algoritmos y operaciones_ incluye explicación teórica (idea, invariantes, terminación, coste) y ejemplo razonado cuando el módulo pertenece a Core. / **EN:** _Algorithms & Operations_ includes theoretical explanation (idea, invariants, termination, cost) and a worked example for Core modules.
- [x] **ES:** Cada caso de la especificación tiene su fila en _Cobertura de pruebas_ (o `Omitido` con razón). / **EN:** Every specification case has its row in _Test coverage_ (or `Omitted` with a reason).
- [x] **ES:** Cada desviación del pseudocódigo, representación (incluyendo `Option`/`Maybe` por restricción para `absent`) o ubicación esperada está en _Adaptaciones idiomáticas_. / **EN:** Every deviation from pseudocode, representation (including `Option`/`Maybe` by restriction for `absent`), or expected location is in _Idiomatic adaptations_.
- [x] **ES:** Cada operación con fallo posible y coste real/mutabilidad está en _Indicadores de fallo_ y _Algoritmos y operaciones_. / **EN:** Every fallible operation and actual cost/mutability is in _Failure indicators_ and _Algorithms & Operations_.
- [x] **ES:** No hay rutas absolutas del autor, credenciales ni salidas inventadas. / **EN:** No author absolute paths, credentials, or invented outputs.
- [x] **ES:** Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe. / **EN:** Relative links resolve inside the repository and the document is bilingual.
- [x] **ES:** Ninguna sección repite en bloque lo que ya dice la especificación. / **EN:** No section copies the specification verbatim.

---

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`08_Efficient_Sort.md`](../../../../docs/core/algorithms/08_Efficient_Sort.md) |
| Guía por familias / Family guide | [`08_Efficient_Sort.md`](../../../../docs/implementations/08_Efficient_Sort.md) |
| Primera base del lenguaje / First language reference | `data_structures_basics` — [`README.md`](../data_structures_basics/README.md) |
| Segunda base del lenguaje / Second language reference | `numbers` — [`README.md`](../../foundations/numbers/README.md) |
| Hermano de la fase / Phase sibling | `naive_sort` — [`README.md`](../naive_sort/README.md) |
| Acta de evidencia / Evidence record | [`purescript.md`](../../../../docs/evidence/algorithms/efficient_sort/purescript.md) |
| Guía de inicialización / Initialisation guide | [`00_Project_Initialization_Guide.md`](../../../../docs/core/00_Project_Initialization_Guide.md) |
| Adaptaciones idiomáticas / Idiomatic adaptations | [`AGENT_Template.md`](../../../../docs/AGENT_Template.md) |
| Validación de la documentación / Documentation validation | [`WORKFLOW.md`](../../../../docs/WORKFLOW.md) |
| Documentación oficial del lenguaje / Language official docs | [PureScript documentation](https://book.purescript.org/) |
| Gestor de paquetes / Package manager | [Spago documentation](https://github.com/purescript/spago) |
