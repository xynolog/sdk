/**
 * The gather-options form of the resource-generate flow.
 *
 * Pure presentational form (no providers): it owns the gather config in local
 * state and emits a `ResourceGatherConfig` on submit. The `children` slot hosts
 * the entity-type exclusion multi-select.
 */
import { describe, it, expect, vi } from 'vitest';
import { render, screen, fireEvent } from '@testing-library/react';
import '@testing-library/jest-dom';
import {
  GATHER_RESOURCE_DEPTH,
  GATHER_RESOURCE_INCLUDE_CONTENT,
  GATHER_RESOURCE_MAX_RESOURCES,
} from '@xynolog/sdk';
import { ConfigureGatherStep } from '../ConfigureGatherStep';

const t = {
  intro: 'Choose what to include.',
  includeContent: 'Include content',
  includeSummary: 'Include summary',
  depth: 'Depth',
  maxResources: 'Max resources',
  gather: 'Gather',
};

describe('ConfigureGatherStep', () => {
  it('renders the intro and the default option values', () => {
    render(<ConfigureGatherStep onGather={vi.fn()} translations={t} />);
    expect(screen.getByText('Choose what to include.')).toBeInTheDocument();
    expect(screen.getByLabelText('Include content')).toHaveProperty(
      'checked',
      GATHER_RESOURCE_INCLUDE_CONTENT,
    );
    expect(screen.getByLabelText('Include summary')).toBeChecked();
    expect(screen.getByLabelText('Depth')).toHaveValue(GATHER_RESOURCE_DEPTH);
    expect(screen.getByLabelText('Max resources')).toHaveValue(
      GATHER_RESOURCE_MAX_RESOURCES,
    );
  });

  it('emits the default config on submit', () => {
    const onGather = vi.fn();
    render(<ConfigureGatherStep onGather={onGather} translations={t} />);
    fireEvent.click(screen.getByRole('button', { name: /Gather/ }));
    expect(onGather).toHaveBeenCalledWith({
      includeContent: GATHER_RESOURCE_INCLUDE_CONTENT,
      includeSummary: true,
      depth: GATHER_RESOURCE_DEPTH,
      maxResources: GATHER_RESOURCE_MAX_RESOURCES,
    });
  });

  it('reflects edits in the emitted config', () => {
    const onGather = vi.fn();
    render(<ConfigureGatherStep onGather={onGather} translations={t} />);
    fireEvent.click(screen.getByLabelText('Include content')); // uncheck
    fireEvent.click(screen.getByLabelText('Include summary')); // uncheck
    fireEvent.change(screen.getByLabelText('Depth'), {
      target: { value: '3' },
    });
    fireEvent.change(screen.getByLabelText('Max resources'), {
      target: { value: '25' },
    });
    fireEvent.click(screen.getByRole('button', { name: /Gather/ }));
    expect(onGather).toHaveBeenCalledWith({
      includeContent: !GATHER_RESOURCE_INCLUDE_CONTENT,
      includeSummary: false,
      depth: 3,
      maxResources: 25,
    });
  });

  it('bounds the depth to the 1 to 3 the protocol takes', () => {
    render(<ConfigureGatherStep onGather={vi.fn()} translations={t} />);
    expect(screen.getByLabelText('Depth')).toHaveAttribute('min', '1');
    expect(screen.getByLabelText('Depth')).toHaveAttribute('max', '3');
  });

  it('the footer is the wizard footer: advance only, no dismissal, no flex', () => {
    // Dismissal lives on the modal's corner ✕/Esc/backdrop, never in a step
    // footer; this is the first step, so no retreat either.
    const { container } = render(
      <ConfigureGatherStep onGather={vi.fn()} translations={t} />,
    );
    const footer = container.querySelector('.xynolog-modal__actions--wizard');
    expect(footer).not.toBeNull();
    const buttons = Array.from(footer!.querySelectorAll('button'));
    expect(buttons).toHaveLength(1);
    expect(buttons[0]!.textContent).not.toMatch(/cancel|✕/i);
    expect(buttons[0]!.className).not.toContain('xynolog-button--flex');
  });

  it('renders the children slot (exclusion picker)', () => {
    render(
      <ConfigureGatherStep onGather={vi.fn()} translations={t}>
        <div>EXCLUDE-SLOT</div>
      </ConfigureGatherStep>,
    );
    expect(screen.getByText('EXCLUDE-SLOT')).toBeInTheDocument();
  });
});
