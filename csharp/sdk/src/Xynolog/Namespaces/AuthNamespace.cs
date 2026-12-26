using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Types;

namespace Xynolog.Namespaces;

/// <summary>The gateway's view of who is signed in.</summary>
internal sealed class AuthNamespace : IAuthNamespace
{
    private readonly HttpTransport transport;

    internal AuthNamespace(HttpTransport transport) => this.transport = transport;

    /// <summary>Asks the gateway for the user the client is signed in as.</summary>
    public Task<UserResponse> MeAsync(CancellationToken cancellation = default) =>
        transport.GetCurrentUserAsync(cancellation);

    /// <summary>Asks the gateway for the address that opens the one file of a resource that has
    /// <paramref name="checksum"/>, for what is given an address and nothing else: an image, a media player, a download
    /// link. It is good for its <see cref="MediaUrl.ExpiresInSeconds"/>, counted from the call.</summary>
    public Task<MediaUrl> MediaUrlAsync(ResourceId resourceId, string checksum, CancellationToken cancellation = default) =>
        transport.GetMediaUrlAsync(resourceId, checksum, cancellation);

    /// <summary>Asks the gateway which authorization server the knowledge base trusts to sign users in.</summary>
    public Task<ProtectedResourceMetadata> ProtectedResourceMetadataAsync(CancellationToken cancellation = default) =>
        transport.GetProtectedResourceMetadataAsync(cancellation);
}
