@file:JvmName("ByteSources")

package xynolog.types

import java.io.ByteArrayInputStream

/** A source of `bytes`, held whole: each opening reads them all, and states their length. */
public fun ByteSource.Companion.of(bytes: ByteArray): ByteSource = ByteSource({ ByteArrayInputStream(bytes) }, bytes.size.toLong())
