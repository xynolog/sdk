import Foundation

// Reading a resource's description (protocol/specs/src/resources/reader-cases.json): a resource's
// representations are one representation or a list of them, and its entity types may be left out.
// These read each, so that nothing that reads a resource narrows those shapes by hand.

/// A resource's representations, in the order it lists them.
func representations(of resource: ResourceDescriptor) -> [Representation] {
  switch resource.representations {
  case .representation(let only): [only]
  case .list(let listed): listed
  }
}

/// A resource's primary representation: its display, wherever its list holds it. Nil for a resource
/// with no display: no other representation stands in for it.
public func primaryRepresentation(_ resource: ResourceDescriptor) -> Representation? {
  representations(of: resource).first { $0.rel == .display }
}

/// The media type of a resource's primary representation, as it is stated. Nil for a resource
/// with no display.
public func primaryMediaType(_ resource: ResourceDescriptor) -> String? {
  primaryRepresentation(resource)?.mediaType
}

/// The entity types a resource states, in the order it states them: none for a resource that
/// states none.
public func resourceEntityTypes(_ resource: ResourceDescriptor) -> [String] {
  guard let stated = resource.entityTypes else { return [] }
  return stated
}
