/// A registry's refusal to activate, or sign in to, a knowledge base it holds no entry of: an id is
/// all it is given, and only a sign-in brings an entry. It refuses alike to sign out of, or remove,
/// one it holds no entry of and no sign-in is stored for: the id names nothing to forget. It names
/// the id and has no code: it is the caller's mistake, and never a wire outcome. The registry
/// changes nothing it holds or keeps.
public struct UnknownKbError: Error, Sendable, Equatable, CustomStringConvertible {
  public let kbId: String
  public var description: String { "The registry holds no knowledge base \(kbId)" }
}
