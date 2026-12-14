module Test.Main where

import Prelude
import Effect (Effect)

import Test.EfficientSortTests as EfficientSortTests

main :: Effect Unit
main = EfficientSortTests.main
