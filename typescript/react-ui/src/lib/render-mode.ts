import { capabilitiesOf, type RenderMode } from '@xynolog/core';

/**
 * How a resource's display is shown, by its media type. `none` is a type with
 * no preview, a type the registry does not list, and a resource with no
 * display, whose media type is `undefined`: there is nothing of it to show, so
 * nothing stands in for it.
 */
export const renderModeOf = (mediaType: string | undefined): RenderMode =>
  mediaType === undefined
    ? 'none'
    : (capabilitiesOf(mediaType)?.render ?? 'none');
