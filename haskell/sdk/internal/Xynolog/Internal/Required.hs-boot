-- Codec holds a value to the table as it is read, and the table's faults are
-- values of models Codec reads.
module Xynolog.Internal.Required where

import Data.Aeson (Value)
import Data.Text (Text)

readNamed :: Text -> Value -> Either Text Value
