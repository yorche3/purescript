module Test.EfficientSortTests where

import Prelude

import Data.Array (filter, foldl, last, length, snoc, sort, updateAtIndices, zip, (!!), (..))
import Data.Foldable (all, for_)
import Data.Maybe (Maybe(..), fromMaybe)
import Data.Tuple (Tuple(..))
import Effect (Effect)
import Effect.Aff (Aff)
import Test.Unit (TestSuite, suite, test)
import Test.Unit.Assert as Assert
import Test.Unit.Main (runTest)

import EfficientSort
  ( Color(..)
  , RBTree
  , RedBlackNode(..)
  , SortSequence(..)
  , heapBuild
  , heapSort
  , mergeSort
  , quickSort
  , rbEmpty
  , rbInsert
  , rbRoot
  , rbToSequence
  , redBlackTreeSort
  , siftDown
  )

-- Casos de prueba de la especificación 08_Efficient_Sort.md.
--
-- Adaptaciones: las secuencias son inmutables, así que quick/heap/merge/
-- rojo-negro devuelven un valor nuevo y la entrada se comprueba por contenido.
-- `Absent` es la ausencia del contrato; se distingue de `Present []`, `[0]` y
-- `[-1]`. Las invariantes de heap y de árbol se verifican aquí, leyendo los
-- helpers e inspectores del contrato (`heapBuild`, `siftDown`, `rbRoot`).

type SortCase =
  { name :: String
  , inputs :: Array (Array Int)
  , outputs :: Array (Array Int)
  }

sortCases :: Array SortCase
sortCases =
  [ { name: "unordered sequence"
    , inputs: [ unorderedInput ]
    , outputs: [ [ 5, 6, 7, 11, 12, 13 ] ]
    }
  , { name: "sequence with duplicates"
    , inputs: [ [ 4, 10, 3, 5, 1, 4 ] ]
    , outputs: [ [ 1, 3, 4, 4, 5, 10 ] ]
    }
  , { name: "all equal", inputs: [ [ 5, 5, 5 ] ], outputs: [ [ 5, 5, 5 ] ] }
  , { name: "ascending"
    , inputs: [ [ 1, 2, 3, 4, 5 ] ]
    , outputs: [ [ 1, 2, 3, 4, 5 ] ]
    }
  , { name: "reverse-ordered sequence"
    , inputs: [ [ 9, 8, 7, 6, 5, 4 ] ]
    , outputs: [ [ 4, 5, 6, 7, 8, 9 ] ]
    }
  , { name: "odd and even sized sequences"
    , inputs: [ [ 3, 1, 2 ], [ 4, 2, 1, 3 ] ]
    , outputs: [ [ 1, 2, 3 ], [ 1, 2, 3, 4 ] ]
    }
  , { name: "sequence with negatives"
    , inputs: [ [ 0, -5, 7, -2, 3 ] ]
    , outputs: [ [ -5, -2, 0, 3, 7 ] ]
    }
  , { name: "two elements"
    , inputs: [ [ 2, 1 ], [ 1, 2 ], [ 1, 1 ] ]
    , outputs: [ [ 1, 2 ], [ 1, 2 ], [ 1, 1 ] ]
    }
  , { name: "repeated negatives"
    , inputs: [ [ -1, 0, -1 ] ]
    , outputs: [ [ -1, -1, 0 ] ]
    }
  , { name: "single element and empty"
    , inputs: [ [ 1 ], [] ]
    , outputs: [ [ 1 ], [] ]
    }
  ]

unorderedInput :: Array Int
unorderedInput = [ 12, 11, 13, 5, 6, 7 ]

sorters :: Array (Tuple String (SortSequence -> SortSequence))
sorters =
  [ Tuple "quickSort" quickSort
  , Tuple "mergeSort" mergeSort
  , Tuple "heapSort" heapSort
  , Tuple "redBlackTreeSort" redBlackTreeSort
  ]

toMaybe :: SortSequence -> Maybe (Array Int)
toMaybe Absent = Nothing
toMaybe (Present xs) = Just xs

count :: Int -> Array Int -> Int
count x xs = length (filter (_ == x) xs)

sameFrequencies :: Array Int -> Array Int -> Boolean
sameFrequencies xs ys = all (\x -> count x xs == count x ys) (xs <> ys)

isNonDecreasing :: Array Int -> Boolean
isNonDecreasing xs = all (\i -> fromMaybe true ((<=) <$> xs !! i <*> xs !! (i + 1))) (0 .. (length xs - 2))

-- Padre >= hijos sobre los primeros `n` elementos (cubre nodos con solo hijo
-- izquierdo cuando `n` es par).
isMaxHeap :: Int -> Array Int -> Boolean
isMaxHeap n xs = all ok (0 .. (n - 1))
  where
  ok i = all (\c -> c >= n || fromMaybe true ((>=) <$> xs !! i <*> xs !! c)) [ 2 * i + 1, 2 * i + 2 ]

check :: String -> Boolean -> Aff Unit
check msg cond = Assert.assert msg cond

sortingSuite :: TestSuite
sortingSuite = suite "sorting and ownership" do
  for_ sorters \(Tuple sorterName sorter) ->
    suite sorterName do
      for_ sortCases \c ->
        test c.name do
          for_ (zip c.inputs c.outputs) \(Tuple standardInput standardOutput) -> do
            let result = toMaybe (sorter (Present standardInput))
            check (sorterName <> " should sort " <> show standardInput <> " into " <> show standardOutput <> " (" <> c.name <> ")")
              (result == Just standardOutput)
            let out = fromMaybe [] result
            check (sorterName <> " should keep the length of " <> show standardInput)
              (length out == length standardInput)
            check (sorterName <> " should keep the frequencies of " <> show standardInput)
              (sameFrequencies standardInput out)
            check (sorterName <> " should return a non-decreasing output for " <> show standardInput)
              (isNonDecreasing out)
      test "absent input" do
        check (sorterName <> " should return absent for absent input")
          (toMaybe (sorter Absent) == Nothing)
        check (sorterName <> " should not confuse absent with present empty")
          (toMaybe (sorter (Present [])) == Just [])
        check (sorterName <> " should keep [0] distinct from absent")
          (toMaybe (sorter (Present [ 0 ])) == Just [ 0 ])
        check (sorterName <> " should keep [-1] distinct from absent")
          (toMaybe (sorter (Present [ -1 ])) == Just [ -1 ])

heapSuite :: TestSuite
heapSuite = suite "heap" do
  test "heapBuild and successive extraction" do
    for_ sortCases \c ->
      for_ c.inputs \standardInput -> do
        let n = length standardInput
        let built = fromMaybe [] (toMaybe (heapBuild (Present standardInput)))
        check ("heapBuild should build a max-heap from " <> show standardInput)
          (isMaxHeap n built && sameFrequencies standardInput built && length built == n)
        let
          step arr i
            | i <= 0 = arr
            | otherwise =
                let
                  swapped = updateAtIndices
                    [ Tuple 0 (fromMaybe 0 (arr !! i)), Tuple i (fromMaybe 0 (arr !! 0)) ]
                    arr
                in
                  fromMaybe [] (toMaybe (siftDown (Present swapped) i 0))
        let
          run arr i
            | i <= 0 = pure unit
            | otherwise = do
                let next = step arr i
                let prefix = foldl (\acc j -> snoc acc (fromMaybe 0 (next !! j))) [] (0 .. (i - 1))
                let suffix = foldl (\acc j -> snoc acc (fromMaybe 0 (next !! j))) [] (i .. (n - 1))
                check ("siftDown should restore the heap in the prefix of " <> show standardInput <> " at size " <> show i)
                  (isMaxHeap i next)
                check ("extraction should leave a sorted suffix for " <> show standardInput <> " at size " <> show i)
                  (isNonDecreasing suffix)
                check ("extraction should keep prefix <= suffix for " <> show standardInput <> " at size " <> show i)
                  (all (\p -> all (p <= _) suffix) prefix)
                run next (i - 1)
        run built (n - 1)
  test "heap helpers on absent" do
    check "heapBuild should return absent for absent input"
      (toMaybe (heapBuild Absent) == Nothing)

-- Invariantes leídas desde el árbol: orden con límites de ancestros, conteos
-- positivos, sin rojo-rojo, sin enlaces rojos a la derecha e igual altura negra.
type Inspection = { ok :: Boolean, blackHeight :: Int, total :: Int }

isNil :: RedBlackNode -> Boolean
isNil Nil = true
isNil _ = false

isRed :: RedBlackNode -> Boolean
isRed (RedBlackNode { color: Red }) = true
isRed _ = false

inspect :: Maybe Int -> Maybe Int -> RedBlackNode -> Inspection
inspect _ _ Nil = { ok: true, blackHeight: 1, total: 0 }
inspect lo hi (RedBlackNode n) =
  { ok: inBounds && n.count > 0 && noRedRed && noRedRight && l.ok && r.ok && l.blackHeight == r.blackHeight
  , blackHeight: l.blackHeight + (if redSelf then 0 else 1)
  , total: n.count + l.total + r.total
  }
  where
  l = inspect lo (Just n.key) n.left
  r = inspect (Just n.key) hi n.right
  inBounds = fromMaybe true ((_ < n.key) <$> lo) && fromMaybe true ((n.key < _) <$> hi)
  redSelf = case n.color of
    Red -> true
    Black -> false
  noRedRed = not (redSelf && (isRed n.left || isRed n.right))
  noRedRight = not (isRed n.right)

treeInputs :: Array (Array Int)
treeInputs =
  [ [ 1, 2 ]
  , [ 3, 2, 1 ]
  , [ 3, 1, 2 ]
  , [ 1, 2, 3, 4, 5, 6, 7 ]
  , [ 7, 6, 5, 4, 3, 2, 1 ]
  , [ 2, 2, 1, 3, 2 ]
  ]

insertAll :: Array Int -> Array RBTree
insertAll = foldl (\acc v -> snoc acc (rbInsert (fromMaybe rbEmpty (last acc)) v)) []

treeSuite :: TestSuite
treeSuite = suite "red-black tree" do
  test "empty tree" do
    check "rbEmpty should have no nodes" (inspect Nothing Nothing (rbRoot rbEmpty)).ok
    check "rbEmpty should emit an empty sequence" (rbToSequence rbEmpty == [])
  for_ treeInputs \standardInput ->
    test ("invariants after each insertion of " <> show standardInput) do
      for_ (zip (1 .. length standardInput) (insertAll standardInput)) \(Tuple k tree) -> do
        let root = rbRoot tree
        let info = inspect Nothing Nothing root
        let inserted = foldl (\acc j -> snoc acc (fromMaybe 0 (standardInput !! j))) [] (0 .. (k - 1))
        check ("tree of " <> show standardInput <> " should satisfy BST, counts, red and height rules after " <> show k <> " insertions")
          info.ok
        check ("root of " <> show standardInput <> " should be black after " <> show k <> " insertions")
          (not (isRed root) && not (isNil root))
        check ("counts of " <> show standardInput <> " should sum to " <> show k)
          (info.total == k)
        check ("in-order of " <> show standardInput <> " should match the sorted insertions after " <> show k)
          (rbToSequence tree == sort inserted)

main :: Effect Unit
main = runTest do
  sortingSuite
  heapSuite
  treeSuite
