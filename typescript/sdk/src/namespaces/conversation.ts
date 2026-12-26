import type {
  Bus,
  CallId,
  ConversationId,
  Instrument,
  ResourceId,
  RunEnd,
  RunId,
  ToolCall,
  ToolCallOutcome,
  TurnId,
} from '@xynolog/core';
import { doneWith } from '../instrument';
import type { ConversationNamespace } from './surface';

/**
 * What is recorded of a model run over a conversation. Each is a confirmed
 * write: it resolves once the Archivist has recorded it, and rejects when it
 * was refused.
 */
export class Conversation implements ConversationNamespace {
  constructor(private readonly wire: Bus) {}

  /**
   * Say that a model is being asked to answer a turn, before it is asked:
   * the turn the messages shown to it begin at, the texts it is given beside
   * them, and the turn from which the tool calls of earlier answers are shown
   * too, when they are.
   */
  async startRun(
    conversationId: ConversationId,
    runId: RunId,
    answersTurnId: TurnId,
    shownFromTurnId: TurnId,
    givenResourceIds: ResourceId[],
    callsShownFromTurnId?: TurnId,
    instrument?: Instrument[],
  ): Promise<void> {
    await this.wire.request('conversation:start-run', {
      conversationId,
      runId,
      answersTurnId,
      shownFromTurnId,
      givenResourceIds,
      callsShownFromTurnId,
      ...doneWith(instrument),
    });
  }

  /** Say which tools a run called at one step, before any of them runs, with what it said beside them. */
  async callTools(
    conversationId: ConversationId,
    runId: RunId,
    calls: ToolCall[],
    said?: string,
    instrument?: Instrument[],
  ): Promise<void> {
    await this.wire.request('conversation:call-tools', {
      conversationId,
      runId,
      calls,
      said,
      ...doneWith(instrument),
    });
  }

  /** Say how a call ended, and what the model was told of it. */
  async returnTool(
    conversationId: ConversationId,
    runId: RunId,
    callId: CallId,
    outcome: ToolCallOutcome,
    told: string,
    instrument?: Instrument[],
  ): Promise<void> {
    await this.wire.request('conversation:return-tool', {
      conversationId,
      runId,
      callId,
      outcome,
      told,
      ...doneWith(instrument),
    });
  }

  /** End a run that gives no answer. One that answers is ended by its turn (`yield.message`). */
  async endRun(
    conversationId: ConversationId,
    runId: RunId,
    outcome: RunEnd,
    reason?: string,
    instrument?: Instrument[],
  ): Promise<void> {
    await this.wire.request('conversation:end-run', {
      conversationId,
      runId,
      outcome,
      reason,
      ...doneWith(instrument),
    });
  }
}
