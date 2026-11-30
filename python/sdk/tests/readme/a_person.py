from pathlib import Path

from xynolog.channels import BRIDGED_CHANNELS
from xynolog.http import DeviceCode, session_from_kept, sign_in_device
from xynolog.sign_in_store import FILE_NAME, SignInStore, state_dir, this_system
from xynolog.timing import ClientTiming, TransportTiming
from xynolog.types import KbTarget


def show(code: DeviceCode) -> None:
    print(f"Open {code.verification_uri} and enter {code.user_code}")


async def as_me(kb: KbTarget, home: str) -> None:
    directory = state_dir(this_system(), home=home, xdg_state_home=None, local_app_data=None)
    if directory is None:
        return
    # The sign-in of the stack `xynolog login` keys as the knowledge base's id.
    kept = SignInStore(Path(directory) / FILE_NAME).entry(kb.id)
    if await kept.held() is None:
        await sign_in_device(kb, kept, show, timing=TransportTiming())
    async with session_from_kept(
        kb, kept=kept, channels=BRIDGED_CHANNELS, client_timing=ClientTiming(), transport_timing=TransportTiming()
    ) as session:
        print(session.user.value, (await session.client.system.status()).version)
