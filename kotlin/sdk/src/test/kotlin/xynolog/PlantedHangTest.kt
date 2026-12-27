package xynolog

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.runBlocking
import org.junit.jupiter.api.Test

class PlantedHangTest {
    @Test
    fun waitsForever(): Unit = runBlocking { CompletableDeferred<Unit>().await() }
}
