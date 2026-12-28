import { describe, it, expect, vi, beforeEach } from 'vitest';
import { render, screen, fireEvent } from '@testing-library/react';
import '@testing-library/jest-dom';
import { NavigationMenu } from '../NavigationMenu';
import type {
  LinkComponentProps,
  RouteBuilder,
} from '../../../contexts/RoutingContext';

describe('NavigationMenu Component', () => {
  const mockLink = vi.fn(
    ({ href, children, className, onClick, ...props }: LinkComponentProps) => (
      <a
        href={href}
        className={className}
        onClick={(e) => {
          e.preventDefault();
          if (onClick) onClick(e);
        }}
        {...props}
      >
        {children}
      </a>
    ),
  );

  const mockRoutes = {
    knowledge: vi.fn(() => '/knowledge'),
  };

  const mockTranslate = vi.fn((key: string) => {
    const translations: Record<string, string> = {
      know: 'Knowledge',
    };
    return translations[key] || key;
  });

  const mockOnItemClick = vi.fn();

  beforeEach(() => {
    mockLink.mockClear();
    mockRoutes.knowledge.mockClear();
    mockTranslate.mockClear();
    mockOnItemClick.mockClear();
  });

  describe('Basic Rendering', () => {
    it('should render knowledge link', () => {
      render(
        <NavigationMenu
          Link={mockLink}
          routes={mockRoutes}
          t={mockTranslate}
        />,
      );

      expect(screen.getByText('Knowledge')).toBeInTheDocument();
      expect(mockTranslate).toHaveBeenCalledWith('know');
    });

    it('should hold the knowledge link and nothing else', () => {
      const { container } = render(
        <NavigationMenu
          Link={mockLink}
          routes={mockRoutes}
          t={mockTranslate}
        />,
      );

      // The menu takes no permission input, so there is no "no permissions"
      // case to render differently.
      const nav = container.querySelector('nav');
      expect(nav?.children).toHaveLength(1);
      expect(nav?.children[0]).toBe(screen.getByText('Knowledge'));
    });
  });

  describe('Link URLs', () => {
    it('should use routes.knowledge for knowledge link', () => {
      render(
        <NavigationMenu
          Link={mockLink}
          routes={mockRoutes}
          t={mockTranslate}
        />,
      );

      expect(mockRoutes.knowledge).toHaveBeenCalled();
      const knowledgeLink = screen.getByText('Knowledge').closest('a');
      expect(knowledgeLink).toHaveAttribute('href', '/knowledge');
    });

    it('should fallback to /know if routes.knowledge is undefined', () => {
      const routesWithoutKnowledge = { ...mockRoutes, knowledge: undefined };

      render(
        <NavigationMenu
          Link={mockLink}
          routes={routesWithoutKnowledge}
          t={mockTranslate}
        />,
      );

      const knowledgeLink = screen.getByText('Knowledge').closest('a');
      expect(knowledgeLink).toHaveAttribute('href', '/know');
    });
  });

  describe('Click Handling', () => {
    it('should call onItemClick when knowledge link is clicked', () => {
      render(
        <NavigationMenu
          Link={mockLink}
          routes={mockRoutes}
          t={mockTranslate}
          onItemClick={mockOnItemClick}
        />,
      );

      const knowledgeLink = screen.getByText('Knowledge');
      fireEvent.click(knowledgeLink);

      expect(mockOnItemClick).toHaveBeenCalledTimes(1);
    });

    it('should not pass onClick when onItemClick is not provided', () => {
      render(
        <NavigationMenu
          Link={mockLink}
          routes={mockRoutes}
          t={mockTranslate}
        />,
      );

      const knowledgeLink = screen.getByText('Knowledge').closest('a');
      expect(knowledgeLink).not.toHaveAttribute('onClick');
    });
  });

  describe('Styling', () => {
    it('should apply base className to container', () => {
      const { container } = render(
        <NavigationMenu
          Link={mockLink}
          routes={mockRoutes}
          t={mockTranslate}
        />,
      );

      expect(container.firstChild).toHaveClass('xynolog-navigation-menu');
    });

    it('should apply custom className with base className to container', () => {
      const { container } = render(
        <NavigationMenu
          Link={mockLink}
          routes={mockRoutes}
          t={mockTranslate}
          className="custom-nav"
        />,
      );

      expect(container.firstChild).toHaveClass('xynolog-navigation-menu');
      expect(container.firstChild).toHaveClass('custom-nav');
    });

    it('should apply semantic link styles to its link', () => {
      render(
        <NavigationMenu
          Link={mockLink}
          routes={mockRoutes}
          t={mockTranslate}
        />,
      );

      expect(screen.getByText('Knowledge')).toHaveClass(
        'xynolog-navigation-menu__link',
      );
    });
  });

  describe('Accessibility', () => {
    it('should have navigation landmark with aria-label', () => {
      const { container } = render(
        <NavigationMenu
          Link={mockLink}
          routes={mockRoutes}
          t={mockTranslate}
        />,
      );

      const nav = container.querySelector('nav');
      expect(nav).toHaveAttribute('aria-label', 'Main navigation');
    });

    it('should mark current page with aria-current', () => {
      render(
        <NavigationMenu
          Link={mockLink}
          routes={mockRoutes}
          t={mockTranslate}
          currentPath="/knowledge"
        />,
      );

      const knowledgeLink = screen.getByText('Knowledge').closest('a');
      expect(knowledgeLink).toHaveAttribute('aria-current', 'page');
    });

    it('should not have aria-current on another page', () => {
      render(
        <NavigationMenu
          Link={mockLink}
          routes={mockRoutes}
          t={mockTranslate}
          currentPath="/elsewhere"
        />,
      );

      const knowledgeLink = screen.getByText('Knowledge').closest('a');
      expect(knowledgeLink).not.toHaveAttribute('aria-current');
    });

    it('should have accessible link text', () => {
      render(
        <NavigationMenu
          Link={mockLink}
          routes={mockRoutes}
          t={mockTranslate}
        />,
      );

      expect(screen.getByText('Knowledge')).toBeInTheDocument();
    });

    it('should have semantic navigation structure', () => {
      const { container } = render(
        <NavigationMenu
          Link={mockLink}
          routes={mockRoutes}
          t={mockTranslate}
        />,
      );

      const nav = container.querySelector('nav');
      expect(nav).toBeInTheDocument();
      const links = nav?.querySelectorAll('a');
      expect(links).toHaveLength(1);
    });
  });

  describe('Translation Integration', () => {
    it('should ask for the text of its link alone', () => {
      render(
        <NavigationMenu
          Link={mockLink}
          routes={mockRoutes}
          t={mockTranslate}
        />,
      );

      expect(mockTranslate.mock.calls).toEqual([['know']]);
    });

    it('should use custom translations', () => {
      const customTranslate = vi.fn((key: string) => {
        const translations: Record<string, string> = {
          know: 'Conocimiento',
        };
        return translations[key] || key;
      });

      render(
        <NavigationMenu
          Link={mockLink}
          routes={mockRoutes}
          t={customTranslate}
        />,
      );

      expect(screen.getByText('Conocimiento')).toBeInTheDocument();
    });
  });

  describe('Edge Cases', () => {
    it('should handle empty routes object', () => {
      render(<NavigationMenu Link={mockLink} routes={{}} t={mockTranslate} />);

      expect(screen.getByText('Knowledge')).toBeInTheDocument();
    });

    it('should handle routes that return null', () => {
      // A host's route builder that returns nothing, which the menu falls back from.
      const nullRoutes: Partial<RouteBuilder> = {
        // @ts-expect-error — no route
        knowledge: () => null,
      };

      render(
        <NavigationMenu
          Link={mockLink}
          routes={nullRoutes}
          t={mockTranslate}
        />,
      );

      // Should fallback to default routes
      const knowledgeLink = screen.getByText('Knowledge').closest('a');
      expect(knowledgeLink).toHaveAttribute('href', '/know');
    });
  });
});
