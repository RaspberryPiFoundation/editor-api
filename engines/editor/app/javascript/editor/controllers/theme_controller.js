import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["nav"];
  static values = { saved: String };

  connect() {
    this.apply(this.savedValue);
  }

  update({ detail: settings }) {
    this.apply(settings?.theme);
  }

  apply(theme) {
    const themeOrDefault = theme || this.preferredTheme();
    this.element.classList.remove("--light", "--dark");
    this.element.classList.add(`--${themeOrDefault}`);
    this.navTargets.forEach((nav) => nav.setAttribute("theme", themeOrDefault));
  }

  preferredTheme() {
    return window.matchMedia("(prefers-color-scheme:dark)").matches
      ? "dark"
      : "light";
  }
}
