-- | Real sessions for consumer tests, over the real client the test supplies.
module Xynolog.Testing.Client (TestSessionOptions (..), TestSession (..), createTestSession) where

import Data.Maybe (fromMaybe)
import Data.Scientific (Scientific)
import Data.Text (Text)
import Xynolog.Client qualified as Client
import Xynolog.Internal.Generated.OptionDefaults qualified as Option
import Xynolog.Retry (RetryOptions)
import Xynolog.Session qualified as Session
import Xynolog.SignIn qualified as SignIn
import Xynolog.Timing.Settings qualified as Timing
import Xynolog.Types (KbTarget)

data TestSessionOptions = TestSessionOptions
  { testSessionOptionsClient :: Client.Client,
    testSessionOptionsId :: Text,
    -- | The knowledge base the session is with. Nothing,
    -- 'Option.testingCreateTestSessionKb'.
    testSessionOptionsKb :: Maybe KbTarget,
    -- | Where the session's sign-in is kept: a sign-in held there is the
    -- session's at its start.
    testSessionOptionsKept :: SignIn.KeptSignIn,
    -- | Epoch seconds. Waits use the separate monotonic clock, never this reading.
    testSessionOptionsWallNow :: IO Scientific,
    testSessionOptionsClock :: RetryOptions,
    testSessionOptionsTiming :: Timing.TransportTiming
  }

data TestSession = TestSession
  { testSessionSession :: Session.Session,
    closeTestSession :: IO ()
  }

-- | A real session over the test's client. It renews nothing and asks nobody
-- who its token is.
createTestSession :: TestSessionOptions -> IO TestSession
createTestSession options = do
  let kb = fromMaybe Option.testingCreateTestSessionKb (testSessionOptionsKb options)
  session <-
    Session.newSession
      (testSessionOptionsClient options)
      ( Session.SessionOptions
          { Session.sessionId = testSessionOptionsId options,
            Session.sessionKb = kb,
            Session.sessionKept = testSessionOptionsKept options,
            Session.sessionInitialToken = Nothing,
            Session.sessionRefresh = Nothing,
            Session.sessionValidate = Nothing,
            Session.sessionOnAuthFailed = const (pure ()),
            Session.sessionWallNow = testSessionOptionsWallNow options
          }
      )
      (testSessionOptionsClock options)
      (testSessionOptionsTiming options)
  pure (TestSession session (Session.dispose session))
