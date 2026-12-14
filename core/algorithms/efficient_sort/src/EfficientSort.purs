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

quickSort :: SortSequence -> SortSequence
quickSort _ = Absent

mergeSort :: SortSequence -> SortSequence
mergeSort _ = Absent

heapSort :: SortSequence -> SortSequence
heapSort _ = Absent

redBlackTreeSort :: SortSequence -> SortSequence
redBlackTreeSort _ = Absent

heapBuild :: SortSequence -> SortSequence
heapBuild _ = Absent

siftDown :: SortSequence -> Int -> Int -> SortSequence
siftDown _ _ _ = Absent

rbEmpty :: RBTree
rbEmpty = RBTree Nil

rbInsert :: RBTree -> Int -> RBTree
rbInsert _ _ = rbEmpty

rbToSequence :: RBTree -> Array Int
rbToSequence _ = []

rbRoot :: RBTree -> RedBlackNode
rbRoot _ = Nil
