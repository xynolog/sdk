@file:JvmName("Resources")

package xynolog.resources

import xynolog.types.Representation
import xynolog.types.RepresentationRel
import xynolog.types.ResourceDescriptor
import xynolog.types.ResourceDescriptorRepresentations

/*
 * Reading a resource's description (protocol/specs/src/resources/reader-cases.json): a
 * resource's representations are one representation or a list of them, and
 * its entity types may be left out. These read each, so that nothing that
 * reads a resource narrows those shapes by hand.
 */

/** Each representation of a resource, in the order it states them. */
internal fun representationsOf(resource: ResourceDescriptor): List<Representation> = when (val stated = resource.representations) {
    is Representation -> listOf(stated)
    is ResourceDescriptorRepresentations.List -> stated.value
}

/** A resource's primary representation: its display, the one whose `rel` says it is. Nothing for a resource with none: no other stands in for it. */
public fun primaryRepresentation(resource: ResourceDescriptor): Representation? = representationsOf(resource).firstOrNull { it.rel == RepresentationRel.Display }

/** The media type of a resource's primary representation, as it is stated. Nothing for a resource with none. */
public fun primaryMediaType(resource: ResourceDescriptor): String? = primaryRepresentation(resource)?.mediaType

/** The entity types a resource states, in the order it states them: none for a resource that states none. */
internal fun resourceEntityTypes(resource: ResourceDescriptor): List<String> = resource.entityTypes.orEmpty()
