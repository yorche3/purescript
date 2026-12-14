-- | Ordenamientos por comparación del módulo 08 (spec `08_Efficient_Sort.md`).
-- |
-- | Contrato: `Absent` es la entrada ausente y devuelve `Absent`; `Present []` es una
-- | secuencia vacía presente. Sin excepciones para validar las entradas.
-- |
-- | Adaptación declarada (V2 funcional, familia F5): las secuencias son `Array Int`
-- | inmutables, así que las cuatro operaciones devuelven un valor nuevo y nunca tocan la
-- | entrada.
-- |   * `quickSort`: tres grupos (menor, igual, mayor) con pivote central por índice; el
-- |     grupo igual no se ordena y conserva todas sus apariciones.
-- |   * `mergeSort`: división a la mitad y fusión estable con un buffer mutable local.
-- |   * `heapSort`: max-heap plano sobre un `STArray` local (acceso y escritura `O(1)`):
-- |     se copia la entrada una vez (`thaw`), se construye y se extrae sobre el buffer.
-- |   * `redBlackTreeSort`: LLRB 2-3 persistente; cada inserción reconstruye `O(log d)`
-- |     nodos y la emisión acumula en un `STArray` con `push` amortizado `O(1)`.
-- |
-- | Costes: quick `O(n log n)` promedio / `O(n^2)` peor con partición lineal por nivel;
-- | merge `O(n log n)` con buffer `O(n)`; heap `O(n log n)` con `O(1)` auxiliar sobre el
-- | buffer mutable y construcción bottom-up `O(n)`; árbol `O(n log(d + 1))` de
-- | construcción y `Theta(n)` de emisión.
-- |
-- | La superficie de prueba (`heapBuild`, `siftDown`, `rbEmpty`, `rbInsert`,
-- | `rbToSequence`, `rbRoot`) no es API de dominio adicional.
module EfficientSort
  ( SortSequence(..)
  , Color(..)
  , RedBlackNode(..)
  , RBTree
  , quickSort
  , mergeSort
  , heapSort
  , redBlackTreeSort
  , heapBuild
  , siftDown
  , rbEmpty
  , rbInsert
  , rbToSequence
  , rbRoot
  ) where

import Prelude

import Control.Monad.ST (ST)
import Data.Array (concat, filter, foldl, index, length, slice)
import Data.Array.ST (STArray)
import Data.Array.ST as ArrayST
import Data.Maybe (Maybe(..))

data SortSequence
  = Absent
  | Present (Array Int)

data Color
  = Red
  | Black

data RedBlackNode
  = Nil
  | RedBlackNode
      { key :: Int
      , count :: Int
      , color :: Color
      , left :: RedBlackNode
      , right :: RedBlackNode
      }

newtype RBTree = RBTree RedBlackNode

-- ===== Quick Sort: tres grupos sobre un array inmutable =====

quickSort :: SortSequence -> SortSequence
quickSort Absent = Absent
quickSort (Present xs) = Present (quickArray xs)

quickArray :: Array Int -> Array Int
quickArray arr
  | length arr <= 1 = arr
  | otherwise = case index arr (length arr / 2) of
      Nothing -> arr
      Just pivot ->
        -- Los intervalos de valores no se solapan: concatenar no reordena nada.
        concat
          [ quickArray (filter (_ < pivot) arr)
          , filter (_ == pivot) arr
          , quickArray (filter (_ > pivot) arr)
          ]

-- ===== Merge Sort: división a la mitad y fusión estable =====

mergeSort :: SortSequence -> SortSequence
mergeSort Absent = Absent
mergeSort (Present xs) = Present (mergeArray xs)

mergeArray :: Array Int -> Array Int
mergeArray arr
  | length arr <= 1 = arr
  | otherwise =
      let
        mid = length arr / 2
        left = mergeArray (slice 0 mid arr)
        right = mergeArray (slice mid (length arr) arr)
      in
        ArrayST.run do
          out <- ArrayST.new
          mergeInto out left right
          pure out

-- | Fusiona `left` y `right` empujando en el buffer; la izquierda gana en igualdad.
mergeInto :: forall h. STArray h Int -> Array Int -> Array Int -> ST h Unit
mergeInto out left right = go 0 0
  where
  leftLength = length left

  rightLength = length right

  go i j
    | i < leftLength, Just a <- index left i, j < rightLength, Just b <- index right j =
        if a <= b then do
          _ <- ArrayST.push a out
          go (i + 1) j
        else do
          _ <- ArrayST.push b out
          go i (j + 1)
    | i < leftLength, Just a <- index left i = do
        _ <- ArrayST.push a out
        go (i + 1) j
    | j < rightLength, Just b <- index right j = do
        _ <- ArrayST.push b out
        go i (j + 1)
    | otherwise = pure unit

-- ===== Heap Sort: max-heap plano sobre un buffer local =====

-- | Intercambia dos posiciones del buffer; los índices ya están validados.
swapST :: forall h. STArray h Int -> Int -> Int -> ST h Unit
swapST st i j = do
  mi <- ArrayST.peek i st
  mj <- ArrayST.peek j st
  case mi, mj of
    Just vi, Just vj -> do
      _ <- ArrayST.poke i vj st
      _ <- ArrayST.poke j vi st
      pure unit
    _, _ -> pure unit

-- | Sift-down iterativo; requiere `0 <= root < n <= length` del buffer.
siftLoop :: forall h. STArray h Int -> Int -> Int -> ST h Unit
siftLoop st n root = go root
  where
  half = n / 2

  go i
    | i >= half = pure unit
    | otherwise = do
        mRoot <- ArrayST.peek i st
        mLeft <- ArrayST.peek (2 * i + 1) st
        case mRoot, mLeft of
          Just rootValue, Just leftValue -> do
            let leftIndex = 2 * i + 1
            let largest0 = if leftValue > rootValue then leftIndex else i
            mLargest <- ArrayST.peek largest0 st
            mRight <- if 2 * i + 2 < n then ArrayST.peek (2 * i + 2) st else pure Nothing
            let chooseRight = case mLargest, mRight of
                  Just lv, Just rv -> rv > lv
                  _, _ -> false
            let target = if chooseRight then 2 * i + 2 else largest0
            if target == i then pure unit
            else do
              swapST st i target
              go target
          _, _ -> pure unit

-- | Construcción bottom-up en `O(n)`.
buildLoop :: forall h. STArray h Int -> Int -> ST h Unit
buildLoop st n = go ((n / 2) - 1)
  where
  go i
    | i < 0 = pure unit
    | otherwise = do
        siftLoop st n i
        go (i - 1)

-- | Extrae el máximo repetidamente hasta dejar el prefijo ordenado.
extractLoop :: forall h. STArray h Int -> Int -> ST h Unit
extractLoop st last
  | last < 1 = pure unit
  | otherwise = do
      swapST st 0 last
      siftLoop st last 0
      extractLoop st (last - 1)

heapBuild :: SortSequence -> SortSequence
heapBuild Absent = Absent
heapBuild (Present xs) = Present (ArrayST.run do
  st <- ArrayST.thaw xs
  buildLoop st (length xs)
  pure st)

-- | Una llamada inválida devuelve `Absent` sin tocar la secuencia.
siftDown :: SortSequence -> Int -> Int -> SortSequence
siftDown (Present xs) n root
  | n <= 0 || n > length xs || root < 0 || root >= n = Absent
  | otherwise = Present (ArrayST.run do
      st <- ArrayST.thaw xs
      siftLoop st n root
      pure st)
siftDown Absent _ _ = Absent

heapSort :: SortSequence -> SortSequence
heapSort Absent = Absent
heapSort (Present xs)
  | length xs <= 1 = Present xs
  | otherwise = Present (ArrayST.run do
      st <- ArrayST.thaw xs
      buildLoop st (length xs)
      extractLoop st (length xs - 1)
      pure st)

-- ===== Red-Black Tree Sort: LLRB 2-3 persistente =====

colorOf :: RedBlackNode -> Color
colorOf Nil = Black
colorOf (RedBlackNode n) = n.color

isRed :: RedBlackNode -> Boolean
isRed node = case colorOf node of
  Red -> true
  Black -> false

leftOf :: RedBlackNode -> RedBlackNode
leftOf Nil = Nil
leftOf (RedBlackNode n) = n.left

rightOf :: RedBlackNode -> RedBlackNode
rightOf Nil = Nil
rightOf (RedBlackNode n) = n.right

opposite :: Color -> Color
opposite Red = Black
opposite Black = Red

-- | Rotación izquierda persistente: reconstruye dos nodos y transfiere el color.
rotateLeft :: RedBlackNode -> RedBlackNode
rotateLeft (RedBlackNode n) = case n.right of
  RedBlackNode r ->
    RedBlackNode
      { key: r.key
      , count: r.count
      , color: n.color
      , left:
          RedBlackNode
            { key: n.key
            , count: n.count
            , color: Red
            , left: n.left
            , right: r.left
            }
      , right: r.right
      }
  Nil -> RedBlackNode n
rotateLeft Nil = Nil

-- | Rotación derecha persistente: reconstruye dos nodos y transfiere el color.
rotateRight :: RedBlackNode -> RedBlackNode
rotateRight (RedBlackNode n) = case n.left of
  RedBlackNode l ->
    RedBlackNode
      { key: l.key
      , count: l.count
      , color: n.color
      , left: l.left
      , right:
          RedBlackNode
            { key: n.key
            , count: n.count
            , color: Red
            , left: l.right
            , right: n.right
            }
      }
  Nil -> RedBlackNode n
rotateRight Nil = Nil

recolor :: RedBlackNode -> RedBlackNode
recolor Nil = Nil
recolor (RedBlackNode n) = RedBlackNode n { color = opposite n.color }

-- | Cambio de colores: el nodo y sus dos hijos rojos invierten su color.
flipColors :: RedBlackNode -> RedBlackNode
flipColors (RedBlackNode n) =
  RedBlackNode n
    { color = opposite n.color
    , left = recolor n.left
    , right = recolor n.right
    }
flipColors Nil = Nil

blacken :: RedBlackNode -> RedBlackNode
blacken Nil = Nil
blacken (RedBlackNode n) = RedBlackNode n { color = Black }

-- | Las tres reglas locales en orden; puede devolver una raíz roja.
repair :: RedBlackNode -> RedBlackNode
repair node =
  let
    afterLeft =
      if isRed (rightOf node) && not (isRed (leftOf node))
        then rotateLeft node
        else node

    afterRight =
      if isRed (leftOf afterLeft) && isRed (leftOf (leftOf afterLeft))
        then rotateRight afterLeft
        else afterLeft
  in
    if isRed (leftOf afterRight) && isRed (rightOf afterRight)
      then flipColors afterRight
      else afterRight

insertNode :: RedBlackNode -> Int -> RedBlackNode
insertNode Nil value =
  repair (RedBlackNode { key: value, count: 1, color: Red, left: Nil, right: Nil })
insertNode (RedBlackNode n) value =
  repair
    ( RedBlackNode
        ( if value < n.key then n { left = insertNode n.left value }
          else if value > n.key then n { right = insertNode n.right value }
          else n { count = n.count + 1 }
        )
    )

-- | Emisión in-order: cada clave se empuja `count` veces; coste `Theta(n)`.
emitInOrder :: forall h. STArray h Int -> RedBlackNode -> ST h Unit
emitInOrder out node = case node of
  Nil -> pure unit
  RedBlackNode n -> do
    emitInOrder out n.left
    pushCount out n.count n.key
    emitInOrder out n.right

pushCount :: forall h. STArray h Int -> Int -> Int -> ST h Unit
pushCount out count key =
  if count <= 0 then pure unit
  else do
    _ <- ArrayST.push key out
    pushCount out (count - 1) key

rbEmpty :: RBTree
rbEmpty = RBTree Nil

-- | Inserción completa: repara el camino recorrido y pinta la raíz de negro.
rbInsert :: RBTree -> Int -> RBTree
rbInsert (RBTree tree) value = RBTree (blacken (insertNode tree value))

rbRoot :: RBTree -> RedBlackNode
rbRoot (RBTree tree) = tree

rbToSequence :: RBTree -> Array Int
rbToSequence (RBTree tree) = ArrayST.run do
  out <- ArrayST.new
  emitInOrder out tree
  pure out

redBlackTreeSort :: SortSequence -> SortSequence
redBlackTreeSort Absent = Absent
redBlackTreeSort (Present xs) =
  Present (rbToSequence (foldl (\tree value -> rbInsert tree value) rbEmpty xs))
