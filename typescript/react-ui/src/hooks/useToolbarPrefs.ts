'use client';

import { useCallback, useEffect, useState } from 'react';
import type {
  ClickAction,
  ShapeType,
} from '../components/annotation/AnnotateToolbar';
import { faultOf, type Motivation } from '@xynolog/core';
import {
  getSelectedShapeForSelectorType,
  saveSelectedShapeForSelectorType,
  type SelectorType,
} from '../lib/media-shapes';

const MODE_KEY = 'annotateMode';
const CLICK_KEY = 'xynolog-toolbar-click';
const SELECTION_KEY = 'xynolog-toolbar-selection';

/** Whether a stored selection names a motivation, as the spec's `Motivation` schema states them. */
const isMotivation = (stored: string): stored is Motivation =>
  faultOf('Motivation', stored) === undefined;

export interface ToolbarPrefs {
  annotateMode: boolean;
  setAnnotateMode: (mode: boolean) => void;
  clickAction: ClickAction;
  setClickAction: (action: ClickAction) => void;
  selectionMotivation: Motivation | null;
  setSelectionMotivation: (motivation: Motivation | null) => void;
  shape: ShapeType;
  setShape: (shape: ShapeType) => void;
}

/**
 * The POLICY layer for toolbar preferences: one shared, localStorage-persisted
 * prefs state, held in a visible page-layer hook and not inside the components.
 * Feed the returned values/setters to every viewer you compose (as its
 * controlled props) and they stay in lockstep and survive remounts. The components themselves hold no persistence
 * and no cross-instance sync; this hook is the one legitimate home for both.
 * Keys are the historical ones, so existing users' prefs carry over.
 *
 * `selectorType` scopes the SHAPE pref exactly as before: per selector type
 * (persisted only for 'svg'; 'fragment' is always rectangle).
 */
export function useToolbarPrefs(
  selectorType: SelectorType = 'text',
): ToolbarPrefs {
  const [annotateMode, setAnnotateModeState] = useState<boolean>(() => {
    if (typeof window !== 'undefined') {
      return localStorage.getItem(MODE_KEY) === 'true';
    }
    return false;
  });
  const setAnnotateMode = useCallback((mode: boolean) => {
    setAnnotateModeState(mode);
    if (typeof window !== 'undefined')
      localStorage.setItem(MODE_KEY, mode.toString());
  }, []);

  const [clickAction, setClickActionState] = useState<ClickAction>(() => {
    if (typeof window !== 'undefined') {
      const stored = localStorage.getItem(CLICK_KEY);
      if (
        stored &&
        ['detail', 'follow', 'jsonld', 'deleting'].includes(stored)
      ) {
        return stored as ClickAction;
      }
    }
    return 'detail';
  });
  const setClickAction = useCallback((action: ClickAction) => {
    setClickActionState(action);
    if (typeof window !== 'undefined') localStorage.setItem(CLICK_KEY, action);
  }, []);

  const [selectionMotivation, setSelectionMotivationState] =
    useState<Motivation | null>(() => {
      if (typeof window !== 'undefined') {
        const stored = localStorage.getItem(SELECTION_KEY);
        if (stored === 'null') return null;
        if (stored && isMotivation(stored)) return stored;
      }
      return 'linking';
    });
  const setSelectionMotivation = useCallback(
    (motivation: Motivation | null) => {
      setSelectionMotivationState(motivation);
      if (typeof window !== 'undefined')
        localStorage.setItem(
          SELECTION_KEY,
          motivation === null ? 'null' : motivation,
        );
    },
    [],
  );

  const [shape, setShapeState] = useState<ShapeType>(() =>
    getSelectedShapeForSelectorType(selectorType),
  );
  // Re-derive the shape when the selector type changes (e.g. PDF ↔ image).
  useEffect(() => {
    setShapeState(getSelectedShapeForSelectorType(selectorType));
  }, [selectorType]);
  const setShape = useCallback(
    (s: ShapeType) => {
      setShapeState(s);
      saveSelectedShapeForSelectorType(selectorType, s);
    },
    [selectorType],
  );

  return {
    annotateMode,
    setAnnotateMode,
    clickAction,
    setClickAction,
    selectionMotivation,
    setSelectionMotivation,
    shape,
    setShape,
  };
}
