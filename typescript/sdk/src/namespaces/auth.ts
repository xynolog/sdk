/**
 * AuthNamespace — the gateway's view of the signed-in principal. Gateway ops
 * only; no bus. Signing in happens at the issuer (`session/oauth.ts`).
 */

import type { ResourceId, components } from '@xynolog/core';
import type { IGatewayOperations } from '@xynolog/core';
import type { AuthNamespace } from './surface';

type ProtectedResourceMetadata =
  components['schemas']['ProtectedResourceMetadata'];

export class Auth implements AuthNamespace {
  constructor(private readonly gateway: IGatewayOperations) {}

  async me(): Promise<components['schemas']['UserResponse']> {
    return this.gateway.getCurrentUser();
  }

  async mediaToken(resourceId: ResourceId): Promise<{ token: string }> {
    return this.gateway.getMediaToken(resourceId);
  }

  async protectedResourceMetadata(): Promise<ProtectedResourceMetadata> {
    return this.gateway.getProtectedResourceMetadata();
  }
}
