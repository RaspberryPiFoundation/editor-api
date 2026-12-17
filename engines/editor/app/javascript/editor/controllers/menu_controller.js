import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["button", "menu"];

  toggle() {
    if (this.menuTarget.hidden) {
      this.open();
    } else {
      this.close();
    }
  }

  open() {
    this.menuTarget.hidden = false;
    this.buttonTarget.setAttribute("aria-expanded", "true");
    this.menuTarget.querySelector("[role=menuitem]").focus();
  }

  close() {
    if (this.menuTarget.hidden) {
      return;
    }

    this.menuTarget.hidden = true;
    this.buttonTarget.setAttribute("aria-expanded", "false");
  }

  closeAndFocusButton() {
    this.close();
    this.buttonTarget.focus();
  }

  closeOnOutsideClick(event) {
    if (!this.element.contains(event.target)) {
      this.close();
    }
  }
}
