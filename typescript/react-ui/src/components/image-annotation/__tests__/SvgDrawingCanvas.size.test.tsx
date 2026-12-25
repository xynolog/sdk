/**
 * The canvas gives its picture the size the picture has.
 *
 * The canvas is as wide as its picture. An SVG can state a ratio and no size,
 * by its `viewBox` alone, and then has no width for the canvas to take: a
 * browser that loaded it, and knows its natural size, lays it out 0 by 0.
 * jsdom lays nothing out, so what is held here is the size the `<img>` is
 * given. A shape is counted in the same size.
 */
import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import { act, render } from '@testing-library/react';
import '@testing-library/jest-dom';
import { resourceId } from '@xynolog/core';
import { SvgDrawingCanvas } from '../SvgDrawingCanvas';

// jsdom's Image never fires onload; the canvas reads a picture's natural size
// from a detached `new Image()`. Each one asked for is kept here by its URL,
// so that a test says when it has loaded, and what size it has.
class FakeImage {
  static asked = new Map<string, FakeImage>();
  onload: (() => void) | null = null;
  naturalWidth = 0;
  naturalHeight = 0;
  set src(url: string) {
    FakeImage.asked.set(url, this);
  }
}

/** The picture at `url` has loaded, and is `width` by `height`. */
function loaded(url: string, width: number, height: number) {
  const image = FakeImage.asked.get(url)!;
  Object.assign(image, { naturalWidth: width, naturalHeight: height });
  act(() => image.onload?.());
}

beforeEach(() => vi.stubGlobal('Image', FakeImage));
afterEach(() => {
  vi.unstubAllGlobals();
  FakeImage.asked.clear();
});

const canvas = (resource: string, url: string) => (
  <SvgDrawingCanvas
    imageUrl={url}
    resourceUri={resourceId(resource)}
    drawingMode={null}
    onLoadError={vi.fn()}
  />
);
const sizeGiven = () => {
  const picture = document.querySelector('img')!;
  return [picture.getAttribute('width'), picture.getAttribute('height')];
};

describe('SvgDrawingCanvas — the size its picture is given', () => {
  it('is the one the picture has, once it has loaded', () => {
    render(canvas('diagram', '/diagram?token=one'));
    expect(sizeGiven()).toEqual([null, null]);

    // A viewBox of 600 by 400 and no size, as Chrome and Safari size it.
    loaded('/diagram?token=one', 225, 150);

    expect(sizeGiven()).toEqual(['225', '150']);
  });

  it('stays while the URL a renewed token makes is loading', () => {
    const { rerender } = render(canvas('diagram', '/diagram?token=one'));
    loaded('/diagram?token=one', 225, 150);

    rerender(canvas('diagram', '/diagram?token=two'));

    expect(sizeGiven()).toEqual(['225', '150']);
  });

  it("is never another resource's", () => {
    const { rerender } = render(canvas('diagram', '/diagram?token=one'));
    loaded('/diagram?token=one', 225, 150);

    rerender(canvas('map', '/map?token=one'));
    expect(sizeGiven()).toEqual([null, null]);

    loaded('/map?token=one', 80, 640);
    expect(sizeGiven()).toEqual(['80', '640']);
  });

  it("is not another resource's that loads after its own", () => {
    const { rerender } = render(canvas('diagram', '/diagram?token=one'));
    rerender(canvas('map', '/map?token=one'));
    loaded('/map?token=one', 80, 640);

    loaded('/diagram?token=one', 225, 150);

    expect(sizeGiven()).toEqual(['80', '640']);
  });
});
