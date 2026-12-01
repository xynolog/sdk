module ByteSourceSelector where

import Data.Int (Int64)
import Xynolog.Types

stated :: ByteSource -> Maybe Int64
stated = byteSourceLength
