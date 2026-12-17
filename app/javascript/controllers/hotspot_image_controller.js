import {
  autoUpdate,
  computePosition,
  flip,
  offset,
  shift,
} from "@floating-ui/dom";
import { Controller } from "@hotwired/stimulus";

const DESKTOP_BREAKPOINT = 769;

export default class extends Controller {
  static targets = ["fallback", "marker", "popover"];

  connect() {
    this.fallbackTargets.forEach((link) => {
      link.hidden = true;
    });

    this.markerTargets.forEach((button) => {
      button.hidden = false;
    });

    this.reset();
  }

  toggle(event) {
    const marker = event.currentTarget;
    marker.focus({ preventScroll: true });
    const wasOpen = marker.getAttribute("aria-expanded") === "true";

    this.reset();

    if (wasOpen) return;

    const popoverId = marker.getAttribute("aria-controls");
    const popover = this.popoverTargets.find(
      (element) => element.id === popoverId,
    );

    if (!popover) return;

    popover.hidden = false;
    marker.setAttribute("aria-expanded", "true");
    this.activeMarker = marker;
    this.activePopover = popover;
    this.positionPopover(marker, popover);
  }

  dismiss(event) {
    if (!this.activeMarker) return;

    event.preventDefault();

    const marker = this.activeMarker;
    this.reset();
    marker.focus();
  }

  closeOutside(event) {
    if (!this.activePopover || this.activePopover.contains(event.target)) return;
    if (this.activeMarker.contains(event.target)) return;

    this.reset();
  }

  reset() {
    this.stopPositioning?.();
    this.stopPositioning = null;

    this.markerTargets.forEach((marker) => {
      marker.setAttribute("aria-expanded", "false");
    });

    this.popoverTargets.forEach((popover) => {
      popover.hidden = true;
    });

    this.activeMarker = null;
    this.activePopover = null;
  }

  positionPopover(marker, popover) {
    const desktopViewport = window.matchMedia(
      `(min-width: ${DESKTOP_BREAKPOINT}px)`,
    );
    let isBelowImage = false;
    this.stopPositioning = autoUpdate(marker, popover, async () => {
      if (!desktopViewport.matches) {
        popover.style.removeProperty("left");
        popover.style.removeProperty("top");

        // Reveal the panel once on opening or reflow, then allow manual scrolling.
        if (!isBelowImage) {
          isBelowImage = true;
          if (popover.contains(document.activeElement)) {
            document.activeElement.scrollIntoView({ block: "nearest", behavior: "instant" });
            return;
          }

          const markerTop = marker.getBoundingClientRect().top - 4;
          const overflow =
            popover.getBoundingClientRect().bottom - window.innerHeight;
          // Keep the focused marker visible even if the panel cannot fit.
          if (overflow > 0 && markerTop > 0) {
            window.scrollBy({ top: Math.min(overflow, markerTop), behavior: "instant" });
          }
        }
        return;
      }

      isBelowImage = false;
      const placement = marker.dataset.desktopPlacement || "top";
      const bounds = {
        boundary: this.element.querySelector(".hotspot-image__canvas"),
        rootBoundary: "document",
        padding: 8,
      };

      const { x, y } = await computePosition(marker, popover, {
        placement,
        strategy: "absolute",
        middleware: [offset(12), flip(bounds), shift(bounds)],
      });

      // Ignore results after closing the popover or leaving the desktop layout.
      if (
        this.activeMarker !== marker ||
        popover.hidden ||
        !desktopViewport.matches
      )
        return;

      Object.assign(popover.style, {
        left: `${x}px`,
        top: `${y}px`,
      });
    });
  }

  disconnect() {
    this.stopPositioning?.();
    this.stopPositioning = null;
  }
}
