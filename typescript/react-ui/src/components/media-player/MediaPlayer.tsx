'use client';

import { useLayoutEffect, useRef, type RefObject } from 'react';
import './MediaPlayer.css';

interface MediaPlayerProps {
  /** The recording's URL, made anew each time its media token is renewed. */
  src: string;
  /** Says that the browser does not play the recording, or was not given it. */
  onLoadError: () => void;
}

/**
 * Gives a player its URL, and each new one after it.
 *
 * An element that is given a URL begins again: paused, at the start, at its
 * default speed. A recording's URL changes while it plays, so the URL is set
 * here and not as a prop, and the player goes on as it was. A place set before
 * the recording has loaded is where it starts.
 */
function useMediaSource(
  player: RefObject<HTMLMediaElement | null>,
  src: string,
): void {
  useLayoutEffect(() => {
    const element = player.current;
    if (!element) return;
    const { currentTime, paused, playbackRate } = element;
    element.defaultPlaybackRate = playbackRate;
    element.src = src;
    element.currentTime = currentTime;
    // A browser that refuses to go on leaves the player paused, and its
    // controls show that.
    if (!paused) element.play().catch(() => {});
  }, [player, src]);
}

/** The browser's own player of a sound recording. */
export function AudioPlayer({ src, onLoadError }: MediaPlayerProps) {
  const player = useRef<HTMLAudioElement>(null);
  useMediaSource(player, src);
  return (
    <audio
      ref={player}
      className="xynolog-media-player xynolog-media-player--audio"
      controls
      preload="metadata"
      onError={onLoadError}
    />
  );
}

/** The browser's own player of a film. */
export function VideoPlayer({ src, onLoadError }: MediaPlayerProps) {
  const player = useRef<HTMLVideoElement>(null);
  useMediaSource(player, src);
  return (
    <video
      ref={player}
      className="xynolog-media-player"
      controls
      playsInline
      preload="metadata"
      onError={onLoadError}
    />
  );
}
