/**
 * A player across a change of its address, which is another each time it is
 * renewed.
 *
 * jsdom plays nothing, so `engine` stands in for the browser, with what HTML's
 * media element load algorithm does when an element is given an address: it
 * pauses, goes back to the start and takes its default speed. A place set
 * before the recording has loaded is where it starts.
 */
import { describe, it, expect, vi } from 'vitest';
import { fireEvent, render } from '@testing-library/react';
import '@testing-library/jest-dom';
import { AudioPlayer, VideoPlayer } from '../MediaPlayer';

const FIRST =
  'http://gateway.test/api/resources/res-1?checksum=c0ffee&token=one';
const RENEWED =
  'http://gateway.test/api/resources/res-1?checksum=c0ffee&token=two';

const player = () =>
  document.querySelector<HTMLMediaElement>('.xynolog-media-player')!;

function engine(element: HTMLMediaElement) {
  const state = { currentTime: 0, paused: true };
  const browser = { plays: 0, refuses: false };
  const speed = { playbackRate: 1, defaultPlaybackRate: 1 };
  const loads: string[] = [];
  // No spy: a spy takes the rejection of a promise it returns, and would hide
  // one that the player leaves.
  const play = async () => {
    browser.plays += 1;
    if (browser.refuses) throw new Error('NotAllowedError');
    state.paused = false;
  };
  Object.defineProperties(element, {
    currentTime: {
      get: () => state.currentTime,
      set: (time: number) => (state.currentTime = time),
    },
    paused: { get: () => state.paused },
    playbackRate: {
      get: () => speed.playbackRate,
      set: (rate: number) => (speed.playbackRate = rate),
    },
    defaultPlaybackRate: {
      get: () => speed.defaultPlaybackRate,
      set: (rate: number) => (speed.defaultPlaybackRate = rate),
    },
    play: { value: play },
    src: {
      get: () => element.getAttribute('src'),
      set: (address: string) => {
        element.setAttribute('src', address);
        loads.push(address);
        state.currentTime = 0;
        state.paused = true;
        speed.playbackRate = speed.defaultPlaybackRate;
      },
    },
  });
  return { loads, browser };
}

describe.each([
  { tag: 'audio', Player: AudioPlayer },
  { tag: 'video', Player: VideoPlayer },
])('the player of $tag', ({ tag, Player }) => {
  const shown = (src: string, onLoadError = vi.fn()) => (
    <Player src={src} onLoadError={onLoadError} />
  );

  it('is the browser’s own player, given the address, and does not start by itself', () => {
    render(shown(FIRST));

    expect(player().tagName.toLowerCase()).toBe(tag);
    expect(player()).toHaveAttribute('src', FIRST);
    expect(player()).toHaveAttribute('controls');
    expect(player()).not.toHaveAttribute('autoplay');
  });

  it('goes on from the same place, at the same speed, when its address is renewed', () => {
    const { rerender } = render(shown(FIRST));
    const element = player();
    const { browser } = engine(element);
    void element.play();
    element.currentTime = 83.25;
    element.playbackRate = 1.5;

    rerender(shown(RENEWED));

    expect(player()).toBe(element);
    expect(element).toHaveAttribute('src', RENEWED);
    expect(element.currentTime).toBe(83.25);
    expect(element.playbackRate).toBe(1.5);
    expect(element.paused).toBe(false);
    expect(browser.plays).toBe(2);
  });

  it('stays paused where it was paused', () => {
    const { rerender } = render(shown(FIRST));
    const element = player();
    const { browser } = engine(element);
    element.currentTime = 12;

    rerender(shown(RENEWED));

    expect(element.currentTime).toBe(12);
    expect(element.paused).toBe(true);
    expect(browser.plays).toBe(0);
  });

  it('is not loaded again while its address stays the same', () => {
    const { rerender } = render(shown(FIRST));
    const { loads } = engine(player());

    rerender(shown(FIRST, vi.fn()));

    expect(loads).toEqual([]);
  });

  // Its own controls then show it paused. A refusal nothing takes would fail
  // this run: Vitest reports each unhandled rejection.
  it('stays paused in a browser that refuses to go on playing', async () => {
    const { rerender } = render(shown(FIRST));
    const element = player();
    const { browser } = engine(element);
    await element.play();
    element.currentTime = 40;
    browser.refuses = true;

    rerender(shown(RENEWED));
    await new Promise((resolve) => setTimeout(resolve));

    expect(browser.plays).toBe(2);
    expect(element.paused).toBe(true);
    expect(element.currentTime).toBe(40);
  });

  it('says when the browser does not play it', () => {
    const onLoadError = vi.fn();
    render(shown(FIRST, onLoadError));

    fireEvent.error(player());

    expect(onLoadError).toHaveBeenCalledOnce();
  });
});
