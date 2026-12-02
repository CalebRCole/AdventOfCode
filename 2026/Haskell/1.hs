import System.Environment (getArgs)
import Data.List (foldl', sortOn)
import Data.Ord (Down (..))
import Data.Maybe (mapMaybe)
import qualified Data.ByteString.Lazy.Char8 as C
import qualified Data.Map as Map

main :: IO ()
main = do
  args <- getArgs
  case args of
    (filePath : _) -> do
      values <- readContents filePath
      printResult "Most Common: " (takeByFrequency Down 3) values
      printResult "Least Common: " (takeByFrequency id 3) values
    [] -> putStrLn "Error: Please provide an input file path."

takeByFrequency :: Ord b => (Int -> b) -> Int -> [Int] -> [Int]
takeByFrequency order n values =
  map fst . take n . sortOn (order . snd) $ Map.toList counts
  where
    counts = foldl' (\acc x -> Map.insertWith (+) x 1 acc) Map.empty values

readContents :: FilePath -> IO [Int]
readContents path = mapMaybe (fmap fst . C.readInt) . C.lines <$> C.readFile path

printResult :: String -> ([Int] -> [Int]) -> [Int] -> IO ()
printResult label selector =
  putStrLn . (label ++) . show . product . selector
