import { Controller } from "@hotwired/stimulus";

const TOAST_DURATION_MS = 3000;

export default class extends Controller {
  connect() {
    this.timeout = setTimeout(() => this.element.remove(), TOAST_DURATION_MS);
  }

  disconnect() {
    clearTimeout(this.timeout);
  }
}
