/**
 * FrameNamespace — the eighth flow's surface.
 *
 * Frame operates on the KB's **schema layer** — the conceptual vocabulary
 * the other seven flows are expressed in. Where yield/mark/match/bind/
 * gather/browse/beckon act on content (resources, annotations, references,
 * attention), Frame acts on what *kinds* of things exist: entity types and
 * tag schemas. Relation/predicate types and ontology imports are not part
 * of it.
 *
 * It owns the vocabulary writes, on the `frame:add-entity-type` and
 * `frame:add-tag-schema` channels. See `protocol/contract/flows/FRAME.md`
 * for the per-flow contract.
 *
 * Live reads of the vocabulary stay on Browse (`browse.entityTypes()`,
 * `browse.tagSchemas()`). Frame owns writes; Browse owns reads. The
 * asymmetry is intentional — re-implementing Browse's cache primitives on
 * Frame for its reads would duplicate machinery without benefit.
 */

import type { Bus, Instrument, TagSchema } from '@xynolog/core';
import { doneWith } from '../instrument';
import type { FrameNamespace } from './surface';

export class Frame implements FrameNamespace {
  constructor(private readonly wire: Bus) {}

  // Writes are confirmed: each awaits the gateway's correlation-keyed
  // `*-add-ok`/`*-add-failed` reply (bridged) via Bus.request and REJECTS on
  // failure — a remote add-failure is surfaced to the caller, never silently
  // dropped.

  /** Whether the vocabulary changed: false for a type that was there. */
  async addEntityType(
    type: string,
    instrument?: Instrument[],
  ): Promise<boolean> {
    const added = await this.wire.request('frame:add-entity-type', {
      tag: type,
      ...doneWith(instrument),
    });
    return added.response.changed;
  }

  /**
   * One request each, in order; the first that fails ends it. Gives the types
   * that were new, in that order.
   */
  async addEntityTypes(
    types: string[],
    instrument?: Instrument[],
  ): Promise<string[]> {
    const added: string[] = [];
    for (const type of types) {
      if (await this.addEntityType(type, instrument)) added.push(type);
    }
    return added;
  }

  /**
   * Whether the vocabulary changed: false for a schema equal to the one under
   * its id. One that differs replaces it.
   */
  async addTagSchema(
    schema: TagSchema,
    instrument?: Instrument[],
  ): Promise<boolean> {
    const added = await this.wire.request('frame:add-tag-schema', {
      schema,
      ...doneWith(instrument),
    });
    return added.response.changed;
  }
}
