/**
 * AuthNamespace — the gateway's view of the signed-in principal. Gateway ops
 * only; no bus. Signing in happens at the issuer (`session/oauth.ts`).
 */

import type {
  MediaUrl,
  ResourceId,
  components,
  ProtectedResourceMetadata,
} from '@xynolog/core';
import type { IGatewayOperations } from '@xynolog/core';
import type { AuthNamespace } from './surface';

export class Auth implements AuthNamespace {
  constructor(private readonly gateway: IGatewayOperations) {}

  async me(): Promise<components['schemas']['UserResponse']> {
    return this.gateway.getCurrentUser();
  }

  async mediaUrl(resourceId: ResourceId, checksum: string): Promise<MediaUrl> {
    return this.gateway.getMediaUrl(resourceId, checksum);
  }

  async protectedResourceMetadata(): Promise<ProtectedResourceMetadata> {
    return this.gateway.getProtectedResourceMetadata();
  }
}
